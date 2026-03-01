import UIKit
import SwiftData

/// Service for generating PDF reports from lease analysis data
/// Story 7.6 - PDF Report Generation
struct PDFExportService {
    
    // MARK: - Constants
    
    private enum Layout {
        static let pageWidth: CGFloat = 612  // US Letter width
        static let pageHeight: CGFloat = 792 // US Letter height
        static let margin: CGFloat = 40
        static let contentWidth: CGFloat = pageWidth - (margin * 2)
        static let headerHeight: CGFloat = 100
        static let footerHeight: CGFloat = 40
        static let contentStartY: CGFloat = headerHeight + 20
        static let clauseSpacing: CGFloat = 20
        static let sectionSpacing: CGFloat = 30
    }
    
    // MARK: - PDF Context Helper
    
    /// Tracks the current state of PDF rendering (current Y position, page number)
    private class PDFContext {
        var currentY: CGFloat
        var currentPage: Int
        let context: UIGraphicsPDFRendererContext
        let lease: Lease
        
        init(context: UIGraphicsPDFRendererContext, lease: Lease) {
            self.currentY = Layout.contentStartY
            self.currentPage = 1
            self.context = context
            self.lease = lease
        }
        
        /// Ensures there's enough space for content, starts a new page if needed
        func ensureSpace(needed: CGFloat) {
            if currentY + needed > Layout.pageHeight - Layout.footerHeight - Layout.margin {
                // Draw footer on current page
                PDFExportService.drawFooter(in: context, pageNumber: currentPage)
                
                // Start new page
                context.beginPage()
                currentPage += 1
                currentY = Layout.contentStartY
                
                // Draw header on new page
                PDFExportService.drawHeader(in: context, lease: lease)
            }
        }
    }
    
    // MARK: - PDF Generation
    
    /// Generates a formatted PDF report from lease data
    /// - Parameter lease: The lease containing scanned pages and flagged clauses
    /// - Returns: PDF data ready for sharing
    static func generatePDF(for lease: Lease) async -> Data {
        // Flatten all clauses from all scans
        let allClauses = lease.scans.flatMap { $0.flaggedClauses }
        
        // Group clauses by risk level
        let highRiskClauses = allClauses.filter { $0.riskLevel == .high }
        let mediumRiskClauses = allClauses.filter { $0.riskLevel == .medium }
        let lowRiskClauses = allClauses.filter { $0.riskLevel == .low }
        
        let pageRect = CGRect(x: 0, y: 0, width: Layout.pageWidth, height: Layout.pageHeight)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        
        let data = renderer.pdfData { context in
            // Start first page
            context.beginPage()
            
            // Create PDF context tracker
            let pdfContext = PDFContext(context: context, lease: lease)
            
            // Draw header
            drawHeader(in: context, lease: lease)
            
            // Draw high risk section
            if !highRiskClauses.isEmpty {
                pdfContext.ensureSpace(needed: 100)
                drawSection(
                    title: "High Risk Issues",
                    clauses: highRiskClauses,
                    color: UIColor.systemRed,
                    pdfContext: pdfContext
                )
            }
            
            // Draw medium risk section
            if !mediumRiskClauses.isEmpty {
                pdfContext.ensureSpace(needed: 100)
                drawSection(
                    title: "Medium Risk Issues",
                    clauses: mediumRiskClauses,
                    color: UIColor.systemOrange,
                    pdfContext: pdfContext
                )
            }
            
            // Draw low risk section
            if !lowRiskClauses.isEmpty {
                pdfContext.ensureSpace(needed: 100)
                drawSection(
                    title: "Low Risk Issues",
                    clauses: lowRiskClauses,
                    color: UIColor.systemGreen,
                    pdfContext: pdfContext
                )
            }
            
            // Draw footer on final page
            drawFooter(in: context, pageNumber: pdfContext.currentPage)
        }
        
        return data
    }
    
    /// Generates PDF file URL with proper filename for sharing
    /// - Parameter lease: The lease to generate PDF for
    /// - Returns: URL to temporary PDF file with filename "[Lease Address] - MoveProof Report.pdf"
    static func generatePDFFileURL(for lease: Lease) async -> URL? {
        let pdfData = await generatePDF(for: lease)
        
        guard !pdfData.isEmpty else { return nil }
        
        // Create filename from lease address
        let sanitizedAddress = lease.address
            .replacingOccurrences(of: "/", with: "-")
            .replacingOccurrences(of: ":", with: "-")
        let filename = "\(sanitizedAddress) - MoveProof Report.pdf"
        
        // Write to temporary directory
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent(filename)
        
        do {
            try pdfData.write(to: fileURL)
            return fileURL
        } catch {
            print("Error writing PDF to file: \(error)")
            return nil
        }
    }
    
    // MARK: - Drawing Methods
    
    private static func drawHeader(in context: UIGraphicsPDFRendererContext, lease: Lease) {
        let headerRect = CGRect(
            x: Layout.margin,
            y: Layout.margin,
            width: Layout.contentWidth,
            height: Layout.headerHeight
        )
        
        // Title
        let titleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .bold),
            .foregroundColor: UIColor.label
        ]
        let title = "MoveProof Lease Analysis Report"
        let titleRect = CGRect(
            x: Layout.margin,
            y: Layout.margin,
            width: Layout.contentWidth,
            height: 30
        )
        title.draw(in: titleRect, withAttributes: titleAttributes)
        
        // Address
        let addressAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18, weight: .semibold),
            .foregroundColor: UIColor.secondaryLabel
        ]
        let addressRect = CGRect(
            x: Layout.margin,
            y: Layout.margin + 35,
            width: Layout.contentWidth,
            height: 25
        )
        lease.address.draw(in: addressRect, withAttributes: addressAttributes)
        
        // Date
        let dateAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .regular),
            .foregroundColor: UIColor.tertiaryLabel
        ]
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .long
        let dateString = "Analyzed: \(dateFormatter.string(from: lease.createdAt))"
        let dateRect = CGRect(
            x: Layout.margin,
            y: Layout.margin + 65,
            width: Layout.contentWidth,
            height: 20
        )
        dateString.draw(in: dateRect, withAttributes: dateAttributes)
    }
    
    private static func drawSection(
        title: String,
        clauses: [FlaggedClause],
        color: UIColor,
        pdfContext: PDFContext
    ) {
        // Section header
        let sectionHeaderAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 18, weight: .bold),
            .foregroundColor: color
        ]
        let sectionHeaderRect = CGRect(
            x: Layout.margin,
            y: pdfContext.currentY,
            width: Layout.contentWidth,
            height: 25
        )
        title.draw(in: sectionHeaderRect, withAttributes: sectionHeaderAttributes)
        pdfContext.currentY += 35
        
        // Draw each clause
        for clause in clauses {
            drawClause(clause, color: color, pdfContext: pdfContext)
        }
        
        pdfContext.currentY += Layout.sectionSpacing
    }
    
    private static func drawClause(
        _ clause: FlaggedClause,
        color: UIColor,
        pdfContext: PDFContext
    ) {
        // Estimate space needed for this clause (approximate)
        pdfContext.ensureSpace(needed: 250)
        
        var currentY = pdfContext.currentY
        
        // Risk badge background
        let badgeWidth: CGFloat = 100
        let badgeHeight: CGFloat = 24
        let badgeRect = CGRect(
            x: Layout.margin,
            y: currentY,
            width: badgeWidth,
            height: badgeHeight
        )
        
        // Draw badge
        let badgePath = UIBezierPath(roundedRect: badgeRect, cornerRadius: 6)
        color.withAlphaComponent(0.1).setFill()
        badgePath.fill()
        
        // Badge text
        let badgeAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .semibold),
            .foregroundColor: color
        ]
        let badgeTextRect = CGRect(
            x: Layout.margin + 8,
            y: currentY + 4,
            width: badgeWidth - 16,
            height: badgeHeight - 8
        )
        clause.riskLevel.label.draw(in: badgeTextRect, withAttributes: badgeAttributes)
        currentY += badgeHeight + 12
        
        // Original text (gray box with monospaced font)
        let originalTextAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedSystemFont(ofSize: 11, weight: .regular),
            .foregroundColor: UIColor.label
        ]
        
        let originalTextBox = CGRect(
            x: Layout.margin,
            y: currentY,
            width: Layout.contentWidth,
            height: 0 // Will be calculated
        )
        
        let originalTextHeight = clause.originalText.boundingRect(
            with: CGSize(width: Layout.contentWidth - 20, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: originalTextAttributes,
            context: nil
        ).height
        
        // Draw gray background for original text
        let textBackgroundRect = CGRect(
            x: Layout.margin,
            y: currentY,
            width: Layout.contentWidth,
            height: originalTextHeight + 20
        )
        UIColor.systemGray6.setFill()
        let textPath = UIBezierPath(roundedRect: textBackgroundRect, cornerRadius: 8)
        textPath.fill()
        
        // Draw border
        UIColor.systemGray4.setStroke()
        textPath.lineWidth = 1
        textPath.stroke()
        
        // Draw original text
        let originalTextRect = CGRect(
            x: Layout.margin + 10,
            y: currentY + 10,
            width: Layout.contentWidth - 20,
            height: originalTextHeight
        )
        clause.originalText.draw(in: originalTextRect, withAttributes: originalTextAttributes)
        currentY += originalTextHeight + 30
        
        // Summary
        let summaryTitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.label
        ]
        let summaryTitleRect = CGRect(
            x: Layout.margin,
            y: currentY,
            width: Layout.contentWidth,
            height: 20
        )
        "What This Means".draw(in: summaryTitleRect, withAttributes: summaryTitleAttributes)
        currentY += 25
        
        let summaryAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .regular),
            .foregroundColor: UIColor.secondaryLabel
        ]
        
        let summaryHeight = clause.summary.boundingRect(
            with: CGSize(width: Layout.contentWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: summaryAttributes,
            context: nil
        ).height
        
        let summaryRect = CGRect(
            x: Layout.margin,
            y: currentY,
            width: Layout.contentWidth,
            height: summaryHeight
        )
        clause.summary.draw(in: summaryRect, withAttributes: summaryAttributes)
        currentY += summaryHeight + 15
        
        // Negotiation guidance
        let guidanceTitleAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.systemBlue
        ]
        let guidanceTitleRect = CGRect(
            x: Layout.margin,
            y: currentY,
            width: Layout.contentWidth,
            height: 20
        )
        "What to Negotiate".draw(in: guidanceTitleRect, withAttributes: guidanceTitleAttributes)
        currentY += 25
        
        let guidanceAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 12, weight: .regular),
            .foregroundColor: UIColor.systemBlue
        ]
        
        let guidanceHeight = clause.negotiationGuidance.boundingRect(
            with: CGSize(width: Layout.contentWidth, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: guidanceAttributes,
            context: nil
        ).height
        
        let guidanceRect = CGRect(
            x: Layout.margin,
            y: currentY,
            width: Layout.contentWidth,
            height: guidanceHeight
        )
        clause.negotiationGuidance.draw(in: guidanceRect, withAttributes: guidanceAttributes)
        currentY += guidanceHeight + Layout.clauseSpacing
        
        // Update PDF context with new Y position
        pdfContext.currentY = currentY
    }
    
    private static func drawFooter(in context: UIGraphicsPDFRendererContext, pageNumber: Int) {
        let footerY = Layout.pageHeight - Layout.margin - 20
        
        let footerAttributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .regular),
            .foregroundColor: UIColor.tertiaryLabel
        ]
        
        let footerText = "Generated by MoveProof — Educational purposes only, not legal advice"
        let footerRect = CGRect(
            x: Layout.margin,
            y: footerY,
            width: Layout.contentWidth,
            height: 20
        )
        
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        
        var attributes = footerAttributes
        attributes[.paragraphStyle] = paragraphStyle
        
        footerText.draw(in: footerRect, withAttributes: attributes)
    }
}

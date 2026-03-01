#!/usr/bin/env python3
"""
Generate iOS mockups for MoveProof using Gemini API (Nano Banana 3)
"""
import os
import json
import base64
import requests
from pathlib import Path

GEMINI_API_KEY = os.environ.get('GEMINI_API_KEY')
API_URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-3.1-flash-image-preview:generateContent"
OUTPUT_DIR = Path("/Users/austenallred/clawd/bmad-factory/projects/moveproof/_bmad-output/planning-artifacts/designs")

# Screen specifications from UX design document
MOCKUPS = [
    {
        "filename": "mockup-01-onboarding-welcome.png",
        "title": "Onboarding Welcome Screen",
        "prompt": """Create a high-fidelity iOS app mockup for iPhone 15 Pro with these exact specifications:

SCREEN: Onboarding Welcome Screen for MoveProof app

TOP 40%: Hero section
- Gradient background from #2563EB (top) to #1E40AF (bottom)
- Illustration: Modern, friendly illustration of person holding iPhone scanning a lease document
- Person's expression transitions from confused to confident
- Clean, minimal style with rounded corners
- Bleeds to edges with no padding

BOTTOM 60%: White content area
- Rounded top corners (24px radius)
- White background (#FFFFFF)

Content (centered, vertically stacked):
- HEADLINE: "Understand Your Lease Before You Sign" 
  • 28pt Bold, #111827 (Gray 900)
  • Max width 300pt, centered
- SUBHEADLINE: "AI-powered clause analysis in seconds"
  • 17pt Regular, #6B7280 (Gray 500)
  • 280pt max width, centered
  • 16pt spacing below headline

BOTTOM SECTION:
- Large blue button "Get Started"
  • Background: #2563EB
  • White text, 17pt Semibold
  • Height 56pt, rounded 12pt corners
  • Full width minus 48pt padding
- Page indicator dots below button (4 dots, first one blue)
- Small footnote at very bottom: "Educational purposes only. Not legal advice." (13pt, gray)

Style: iOS 18 native design, SF Pro font, clean modern UI, proper spacing, safe area insets for notch and home indicator."""
    },
    {
        "filename": "mockup-02-onboarding-camera-permission.png",
        "title": "Onboarding Camera Permission Screen",
        "prompt": """Create a high-fidelity iOS app mockup for iPhone 15 Pro:

SCREEN: Camera Permission Request

Layout (centered vertically on white background):
- TOP 30%: Large camera icon
  • SF Symbol camera.fill style
  • 80pt size, #2563EB blue color
  • Circular background (#F9FAFB gray), 140pt diameter
  • Centered

MIDDLE SECTION (centered, max width 320pt):
- HEADLINE: "MoveProof Needs Camera Access"
  • 28pt Bold, #111827 (Gray 900)
  • Centered alignment
- EXPLANATION TEXT: "To scan your lease pages, we need permission to use your camera. Your photos are never uploaded — OCR happens on-device."
  • 17pt Regular, #6B7280 (Gray 600)
  • Centered alignment
  • 24pt spacing from headline
- PRIVACY NOTE: "🔒 100% private — all processing on your device"
  • 16pt Regular, #6B7280 (Gray 500)
  • Centered, subtle emphasis

BOTTOM:
- Blue button "Allow Camera Access"
  • Background: #2563EB
  • White text, height 56pt
  • Rounded 12pt corners
  • Full width minus 48pt padding
  • 24pt from bottom safe area

Style: iOS 18 native, clean white background, proper spacing, safe area insets for iPhone 15 Pro notch."""
    },
    {
        "filename": "mockup-03-home-empty-state.png",
        "title": "Home Screen (Empty State)",
        "prompt": """Create a high-fidelity iOS app mockup for iPhone 15 Pro:

SCREEN: Home Screen - Empty State

NAVIGATION BAR:
- Large title "MoveProof" (34pt Bold, #111827)
- Gear icon (settings) in top right
- White background

CENTER (vertically centered):
- Empty state illustration: Folder with magnifying glass
  • Size: 160×160pt
  • Color: #D1D5DB (subtle gray)
  • Simple, minimal line-art style
- HEADLINE: "Scan Your First Lease"
  • 22pt Bold, #111827 (Gray 900)
  • Centered, 280pt max width
- SUBHEADLINE: "Get instant AI analysis of risky clauses"
  • 17pt Regular, #6B7280 (Gray 500)
  • Centered, 260pt max width

BOTTOM SECTION:
- Primary button "Scan Lease" with camera icon
  • Height 64pt, #2563EB background
  • White text with camera.fill icon leading
  • Rounded 16pt corners
  • Soft shadow: 0 8pt 16pt rgba(37, 99, 235, 0.2)
- Secondary button above: "Import from Photos" with photo icon
  • Height 56pt, #F3F4F6 background
  • #374151 text color
  • Rounded 12pt corners
  • 12pt spacing between buttons
- Both buttons full width minus 32pt padding
- 32pt from bottom safe area

Style: iOS 18 native, clean interface, proper spacing and safe areas."""
    },
    {
        "filename": "mockup-04-camera-scan-interface.png",
        "title": "Camera/Scan Interface",
        "prompt": """Create a high-fidelity iOS app mockup for iPhone 15 Pro:

SCREEN: Camera Scan Interface (full-screen camera view)

BACKGROUND: Realistic camera viewfinder showing a lease document
- Document partially visible in frame
- Slight blur around edges to simulate depth

TOP BAR (semi-transparent overlay):
- Black/40% opacity blur background
- X close button (left, white)
- "Page 1 of 1" text (center, white 16pt)
- Flash toggle icon (right, bolt.slash white)

CENTER OVERLAY:
- Document frame guide (white rounded rectangle outline)
- Corner brackets highlighted (white, 4pt thick)
- Green edge detection box around detected document
- Below frame: "Tap to capture" text
  • White text on black/50% opacity pill
  • 16pt Semibold
  • Rounded 20pt corners

BOTTOM BAR (semi-transparent overlay):
- Black/60% opacity blur background, height 140pt
- CENTER: Large circular shutter button
  • 80pt diameter, white outer ring
  • 64pt inner circle #2563EB blue
  • camera.fill icon white
- LEFT: Library thumbnail (48pt square, rounded 8pt, white border)
- RIGHT: Auto/Manual toggle
  • wand.and.stars icon (white)
  • "Auto" text below (white, 13pt)

Style: iOS camera interface, realistic viewfinder, professional photo capture UI with proper overlays and controls."""
    },
    {
        "filename": "mockup-05-clause-analysis-results.png",
        "title": "Clause Analysis Results Screen",
        "prompt": """Create a high-fidelity iOS app mockup for iPhone 15 Pro:

SCREEN: Clause Analysis Results

NAVIGATION BAR:
- Title "Scan Results" (17pt Semibold)
- Back button (left, chevron.left)
- More menu button (right, ellipsis.circle)

RISK SUMMARY CARD (top of scroll view):
- White background with 2pt #E5E7EB border
- Rounded 16pt corners, 20pt padding
- Subtle shadow: 0 2pt 8pt rgba(0,0,0,0.04)
- HEADLINE: "Risk Assessment" (20pt Semibold, #111827)
- Risk badges in horizontal row:
  • "3 High" - Red badge (#FEF2F2 bg, #B91C1C text, triangle icon)
  • "5 Medium" - Amber badge (#FFFBEB bg, #B45309 text, circle icon)
  • "2 Low" - Green badge (#F0FDF4 bg, #15803D text, checkmark icon)
- Overall assessment below badges:
  • Amber background (#FFFBEB), 12pt padding, rounded 8pt
  • "⚠️ This lease has several clauses worth negotiating before signing."
  • 17pt Regular, #78350F text

CLAUSE LIST (scrollable):
First clause card:
- White background, 2pt #FECACA (red) border, rounded 16pt
- 16pt padding
- Top: "High Risk" badge (red, small, with triangle icon)
- Title: "Automatic Lease Renewal" (17pt Semibold, #111827)
- Summary: "Your lease will automatically renew..." (17pt Regular, #6B7280, 3 line max)
- Right chevron icon

Second clause card (visible):
- Same style but amber/yellow border (#FDE68A)
- "Medium Risk" badge
- Different title and content

BOTTOM ACTION BAR:
- White background with 1pt #E5E7EB top border
- Two buttons side by side:
  • "Save" button (left) - Gray background, folder icon
  • "Share Report" button (right) - Blue #2563EB, share icon
- Both 56pt height, rounded 12pt

Style: iOS 18 native, clean card-based layout, color-coded risk system, proper spacing."""
    },
    {
        "filename": "mockup-06-scan-history.png",
        "title": "Scan History Screen",
        "prompt": """Create a high-fidelity iOS app mockup for iPhone 15 Pro:

SCREEN: My Leases (Scan History)

NAVIGATION BAR:
- Title "My Leases" (17pt Semibold)
- Back button (left, chevron.left)
- More menu button (right, ellipsis.circle)

LEASE LIST (scrollable):

First lease card:
- White background with 1pt #E5E7EB border
- Rounded 12pt corners, 16pt padding
- Subtle shadow: 0 1pt 4pt rgba(0,0,0,0.04)
- LEFT: Document icon (doc.text.fill)
  • 32pt size, #2563EB color
  • Circular #EFF6FF background, 48pt diameter
- RIGHT CONTENT:
  • "123 Main St Apt 4B" (17pt Semibold, #111827)
  • "Scanned Feb 28 • 5 pages" (16pt Regular, #6B7280)
  • Risk summary: "3 High • 5 Medium" (13pt Semibold, color-coded)
- Far right: Chevron icon

Second lease card:
- Same layout
- "456 Oak Avenue #2" address
- "Scanned Feb 25 • 8 pages"
- "1 High • 3 Medium" risk summary

Third lease card:
- "789 Pine Street Apt 10"
- "Scanned Feb 20 • 3 pages"
- "0 High • 2 Medium • 4 Low" risk summary

Cards have 12pt spacing between them, 16pt horizontal padding from screen edges.

Style: iOS 18 native list design, clean card layout, consistent spacing, color-coded risk indicators."""
    },
    {
        "filename": "mockup-07-paywall-screen.png",
        "title": "Paywall Screen (3-tier pricing)",
        "prompt": """Create a high-fidelity iOS app mockup for iPhone 15 Pro:

SCREEN: Paywall - Choose Your Plan

HEADER:
- Large title "Unlock Unlimited Scans" (34pt Bold, #111827)
- Subtitle "Choose the plan that works for you" (17pt Regular, #6B7280)
- 24pt horizontal padding, 48pt top padding

PRICING CARDS (vertical stack, scrollable):

ANNUAL PLAN CARD (hero, highlighted):
- "BEST VALUE" badge floating above (amber #F59E0B, white text)
- Gradient background #2563EB → #1E40AF
- 3pt #FCD34D border (amber highlight)
- Rounded 20pt corners, 24pt padding
- Heavy shadow: 0 8pt 24pt rgba(37,99,235,0.25)
- Content (all white text):
  • "Annual" (22pt Bold)
  • "$19.99/year" (34pt Bold)
  • "$1.67/month" below (16pt, 80% opacity)
  • Star icon + "Most popular" (16pt Semibold, amber tint)
  • "Start Annual Plan" button (white bg, blue text, 56pt height)

MONTHLY PLAN CARD:
- White background, 2pt #E5E7EB border
- Rounded 20pt corners, 24pt padding
- Light shadow
- Content (#111827 text):
  • "Monthly" (22pt Bold)
  • "$3.99/month" (34pt Bold)
  • "Billed monthly, cancel anytime" (16pt Regular, gray)
  • "Start Monthly Plan" button (gray bg, 56pt height)

LIFETIME PLAN CARD:
- Same white card style
- "Lifetime" (22pt Bold)
- "$29.99" (34pt Bold)
- "One-time purchase, yours forever" (gray text)
- Green checkmark + "Best for frequent movers" (16pt, gray)
- "Buy Lifetime Access" button (gray bg, 56pt height)

16pt spacing between cards.

FEATURES LIST (below cards):
- "All plans include:" header
- Checkmark bullets (blue):
  • "Unlimited lease scans"
  • "Save unlimited leases"
  • "iCloud sync across devices"
  • "Export full reports as PDF"

Style: iOS 18 native, premium pricing page, clear hierarchy, gradient hero card."""
    }
]

def generate_image(prompt, filename):
    """Generate image using Gemini API (Nano Banana 3)"""
    print(f"\n🎨 Generating: {filename}")
    print(f"   Prompt length: {len(prompt)} characters")
    
    headers = {
        "x-goog-api-key": GEMINI_API_KEY,
        "Content-Type": "application/json"
    }
    
    payload = {
        "contents": [{
            "parts": [
                {"text": prompt}
            ]
        }],
        "generationConfig": {
            "responseModalities": ["IMAGE", "TEXT"]
        }
    }
    
    try:
        response = requests.post(API_URL, headers=headers, json=payload, timeout=120)
        response.raise_for_status()
        
        data = response.json()
        
        # Extract image from response
        if 'candidates' in data and len(data['candidates']) > 0:
            parts = data['candidates'][0].get('content', {}).get('parts', [])
            
            for part in parts:
                if 'inlineData' in part:
                    mime_type = part['inlineData'].get('mimeType', '')
                    if mime_type.startswith('image/'):
                        image_data = part['inlineData']['data']
                        
                        # Save image
                        output_path = OUTPUT_DIR / filename
                        with open(output_path, 'wb') as f:
                            f.write(base64.b64decode(image_data))
                        
                        print(f"   ✅ Saved to: {output_path}")
                        return True
        
        print(f"   ⚠️ No image data in response")
        print(f"   Response: {json.dumps(data, indent=2)[:500]}")
        return False
        
    except requests.exceptions.RequestException as e:
        print(f"   ❌ API Error: {e}")
        if hasattr(e, 'response') and e.response is not None:
            print(f"   Response: {e.response.text[:500]}")
        return False
    except Exception as e:
        print(f"   ❌ Error: {e}")
        return False

def main():
    """Generate all mockups"""
    if not GEMINI_API_KEY:
        print("❌ GEMINI_API_KEY environment variable not set")
        return 1
    
    print("🍌 Nano Banana 3 - iOS Mockup Generator")
    print(f"📁 Output directory: {OUTPUT_DIR}")
    print(f"🎯 Generating {len(MOCKUPS)} mockups...")
    
    success_count = 0
    fail_count = 0
    
    for mockup in MOCKUPS:
        if generate_image(mockup['prompt'], mockup['filename']):
            success_count += 1
        else:
            fail_count += 1
    
    print(f"\n" + "="*60)
    print(f"✅ Successfully generated: {success_count}/{len(MOCKUPS)}")
    print(f"❌ Failed: {fail_count}/{len(MOCKUPS)}")
    print(f"📁 Output location: {OUTPUT_DIR}")
    print("="*60)
    
    return 0 if fail_count == 0 else 1

if __name__ == "__main__":
    exit(main())

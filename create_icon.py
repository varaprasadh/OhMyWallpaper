#!/usr/bin/env python3
import os
from PIL import Image, ImageDraw, ImageFont
import subprocess

# Create a simple icon with gradient and text
def create_app_icon():
    # Create base icon at 1024x1024 (recommended size for macOS)
    size = 1024
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    # Create gradient background
    for y in range(size):
        # Gradient from blue to purple
        r = int(100 + (y / size) * 100)
        g = int(50 + (y / size) * 50)
        b = int(200 - (y / size) * 50)
        draw.rectangle([(0, y), (size, y+1)], fill=(r, g, b, 255))
    
    # Draw rounded rectangle
    margin = 100
    draw.rounded_rectangle(
        [(margin, margin), (size-margin, size-margin)],
        radius=150,
        fill=(255, 255, 255, 230),
        outline=(255, 255, 255, 255),
        width=20
    )
    
    # Draw PNG text
    try:
        # Try to use a system font
        font_size = 280
        font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", font_size)
    except:
        font = ImageFont.load_default()
    
    text = "PNG"
    bbox = draw.textbbox((0, 0), text, font=font)
    text_width = bbox[2] - bbox[0]
    text_height = bbox[3] - bbox[1]
    
    x = (size - text_width) // 2
    y = (size - text_height) // 2 - 50
    
    # Draw text with shadow
    draw.text((x+10, y+10), text, fill=(0, 0, 0, 100), font=font)
    draw.text((x, y), text, fill=(100, 50, 200), font=font)
    
    # Draw small image icon
    img_icon_size = 200
    img_x = (size - img_icon_size) // 2
    img_y = size // 2 + 100
    
    # Draw image icon frame
    draw.rectangle(
        [(img_x, img_y), (img_x + img_icon_size, img_y + img_icon_size * 0.7)],
        fill=(150, 100, 250),
        outline=(100, 50, 200),
        width=8
    )
    
    # Draw mountain scene in frame
    points = [
        (img_x + 20, img_y + img_icon_size * 0.5),
        (img_x + img_icon_size * 0.3, img_y + 20),
        (img_x + img_icon_size * 0.5, img_y + img_icon_size * 0.3),
        (img_x + img_icon_size * 0.7, img_y + 10),
        (img_x + img_icon_size - 20, img_y + img_icon_size * 0.4),
        (img_x + img_icon_size - 20, img_y + img_icon_size * 0.7 - 8),
        (img_x + 20, img_y + img_icon_size * 0.7 - 8)
    ]
    draw.polygon(points, fill=(255, 255, 255))
    
    # Draw sun
    draw.ellipse(
        [(img_x + img_icon_size - 80, img_y + 20), 
         (img_x + img_icon_size - 30, img_y + 70)],
        fill=(255, 220, 100)
    )
    
    return img

# Create icon and save in multiple sizes
print("Creating app icon...")
icon = create_app_icon()

# Save the main icon
icon.save("AppIcon.png")

# Create iconset directory
iconset_dir = "AppIcon.iconset"
os.makedirs(iconset_dir, exist_ok=True)

# Define icon sizes needed for macOS
sizes = [
    (16, "16x16"),
    (32, "16x16@2x"),
    (32, "32x32"),
    (64, "32x32@2x"),
    (128, "128x128"),
    (256, "128x128@2x"),
    (256, "256x256"),
    (512, "256x256@2x"),
    (512, "512x512"),
    (1024, "512x512@2x")
]

# Generate all required sizes
for size, name in sizes:
    resized = icon.resize((size, size), Image.Resampling.LANCZOS)
    resized.save(f"{iconset_dir}/icon_{name}.png")

# Convert to icns format
print("Converting to icns format...")
subprocess.run(["iconutil", "-c", "icns", iconset_dir])

print("Icon created successfully!")
print("Files created:")
print("- AppIcon.png (original)")
print("- AppIcon.icns (for macOS app)")
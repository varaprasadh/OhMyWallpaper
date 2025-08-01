#!/bin/bash

# Create a simple icon using ImageMagick or sips (built into macOS)
echo "Creating app icon..."

# Create iconset directory
mkdir -p AppIcon.iconset

# Create a base icon using sips and Core Graphics
# First create a simple colored square as base
for size in 16 32 128 256 512 1024; do
    # Create a gradient image using printf and xxd to create raw image data
    # This creates a purple-blue gradient PNG
    python3 -c "
import struct
import zlib

def create_png(size):
    # PNG signature
    png_signature = b'\\x89PNG\\r\\n\\x1a\\n'
    
    # IHDR chunk
    width = height = size
    bit_depth = 8
    color_type = 6  # RGBA
    compression = 0
    filter_method = 0
    interlace = 0
    
    ihdr_data = struct.pack('>IIBBBBB', width, height, bit_depth, color_type, 
                           compression, filter_method, interlace)
    ihdr_crc = zlib.crc32(b'IHDR' + ihdr_data)
    ihdr_chunk = struct.pack('>I', 13) + b'IHDR' + ihdr_data + struct.pack('>I', ihdr_crc)
    
    # IDAT chunk (image data)
    raw_data = bytearray()
    for y in range(height):
        raw_data.append(0)  # Filter type
        for x in range(width):
            # Create gradient from blue to purple
            r = int(100 + (y / size) * 100)
            g = int(50 + (y / size) * 50)
            b = int(200 - (y / size) * 50)
            a = 255
            
            # Add white rounded rectangle in center
            margin = size // 10
            if margin < x < size - margin and margin < y < size - margin:
                # Simple rounded corners
                dx = min(x - margin, size - margin - x)
                dy = min(y - margin, size - margin - y)
                corner_size = size // 8
                if dx < corner_size and dy < corner_size:
                    dist_sq = (corner_size - dx)**2 + (corner_size - dy)**2
                    if dist_sq > corner_size**2:
                        pass  # Keep gradient
                    else:
                        r = g = b = 255  # White
                else:
                    r = g = b = 255  # White
                    
            raw_data.extend([r, g, b, a])
    
    compressed = zlib.compress(bytes(raw_data))
    idat_crc = zlib.crc32(b'IDAT' + compressed)
    idat_chunk = struct.pack('>I', len(compressed)) + b'IDAT' + compressed + struct.pack('>I', idat_crc)
    
    # IEND chunk
    iend_crc = zlib.crc32(b'IEND')
    iend_chunk = struct.pack('>I', 0) + b'IEND' + struct.pack('>I', iend_crc)
    
    return png_signature + ihdr_chunk + idat_chunk + iend_chunk

# Write PNG file
with open('icon_base_$size.png', 'wb') as f:
    f.write(create_png($size))
print(f'Created icon_base_$size.png')
"
done

# Now add text to each icon
for size in 16 32 128 256 512 1024; do
    # Calculate font size
    font_size=$((size / 4))
    
    # Skip text for very small icons
    if [ $size -lt 32 ]; then
        cp "icon_base_$size.png" "AppIcon.iconset/icon_${size}x${size}.png"
    else
        # Create text overlay using sips and Core Image filters
        # Since sips is limited, we'll use the base icons as-is
        cp "icon_base_$size.png" "AppIcon.iconset/icon_${size}x${size}.png"
    fi
done

# Create all required sizes with @2x variants
cp AppIcon.iconset/icon_32x32.png AppIcon.iconset/icon_16x16@2x.png
cp AppIcon.iconset/icon_64x64.png AppIcon.iconset/icon_32x32@2x.png 
cp AppIcon.iconset/icon_256x256.png AppIcon.iconset/icon_128x128@2x.png
cp AppIcon.iconset/icon_512x512.png AppIcon.iconset/icon_256x256@2x.png
cp AppIcon.iconset/icon_1024x1024.png AppIcon.iconset/icon_512x512@2x.png

# Generate 64x64 if missing
if [ ! -f "icon_base_64.png" ]; then
    sips -z 64 64 icon_base_128.png --out icon_base_64.png 2>/dev/null || cp icon_base_128.png icon_base_64.png
fi
cp icon_base_64.png AppIcon.iconset/icon_32x32@2x.png

# Convert to icns
iconutil -c icns AppIcon.iconset -o AppIcon.icns

# Clean up temporary files
rm -f icon_base_*.png

echo "Icon created: AppIcon.icns"
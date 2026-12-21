"""
Sample Data and Test Image Generator
====================================
Generates sample leaf images for testing all supported crop diseases
with authentic agricultural leaf colors, lesions, spots, and blight patterns.
Uses Pillow and NumPy.
"""

import os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "sample_images")
os.makedirs(OUTPUT_DIR, exist_ok=True)

CLASSES = [
    {"file": "tomato_healthy.jpg", "crop": "Tomato", "disease": "Tomato Healthy", "shape": "broad", "type": "healthy"},
    {"file": "tomato_early_blight.jpg", "crop": "Tomato", "disease": "Tomato Early Blight", "shape": "broad", "type": "concentric_blight"},
    {"file": "tomato_late_blight.jpg", "crop": "Tomato", "disease": "Tomato Late Blight", "shape": "broad", "type": "water_soaked_blight"},
    {"file": "tomato_bacterial_spot.jpg", "crop": "Tomato", "disease": "Tomato Bacterial Spot", "shape": "broad", "type": "dark_specks"},
    {"file": "potato_healthy.jpg", "crop": "Potato", "disease": "Potato Healthy", "shape": "broad", "type": "healthy"},
    {"file": "potato_early_blight.jpg", "crop": "Potato", "disease": "Potato Early Blight", "shape": "broad", "type": "concentric_blight"},
    {"file": "potato_late_blight.jpg", "crop": "Potato", "disease": "Potato Late Blight", "shape": "broad", "type": "water_soaked_blight"},
    {"file": "pepper_healthy.jpg", "crop": "Pepper Bell", "disease": "Pepper Bell Healthy", "shape": "broad", "type": "healthy"},
    {"file": "pepper_bacterial_spot.jpg", "crop": "Pepper Bell", "disease": "Pepper Bell Bacterial Spot", "shape": "broad", "type": "dark_specks"},
    {"file": "corn_rust.jpg", "crop": "Corn (Maize)", "disease": "Corn Common Rust", "shape": "broad", "type": "rust_pustules"},
    {"file": "rice_healthy.jpg", "crop": "Rice", "disease": "Rice Healthy", "shape": "narrow", "type": "healthy"},
    {"file": "rice_leaf_blast.jpg", "crop": "Rice", "disease": "Rice Leaf Blast", "shape": "narrow", "type": "diamond_blast"},
    {"file": "rice_brown_spot.jpg", "crop": "Rice", "disease": "Rice Brown Spot", "shape": "narrow", "type": "brown_oval_spot"},
    {"file": "rice_bacterial_leaf_blight.jpg", "crop": "Rice", "disease": "Rice Bacterial Leaf Blight", "shape": "narrow", "type": "marginal_blight"},
    {"file": "arecanut_healthy.jpg", "crop": "Arecanut", "disease": "Arecanut Healthy", "shape": "frond", "type": "healthy"},
    {"file": "arecanut_yellow_leaf.jpg", "crop": "Arecanut", "disease": "Arecanut Yellow Leaf Disease", "shape": "frond", "type": "yellow_frond"},
    {"file": "arecanut_leaf_spot.jpg", "crop": "Arecanut", "disease": "Arecanut Leaf Spot", "shape": "frond", "type": "brown_oval_spot"},
    {"file": "arecanut_mahali_koleroga.jpg", "crop": "Arecanut", "disease": "Arecanut Mahali (Koleroga)", "shape": "frond", "type": "water_soaked_blight"},
    {"file": "coffee_healthy.jpg", "crop": "Coffee", "disease": "Coffee Healthy", "shape": "oval", "type": "healthy"},
    {"file": "coffee_leaf_rust.jpg", "crop": "Coffee", "disease": "Coffee Leaf Rust", "shape": "oval", "type": "orange_rust"},
    {"file": "coffee_brown_eye_spot.jpg", "crop": "Coffee", "disease": "Coffee Brown Eye Spot", "shape": "oval", "type": "eye_spot"},
    {"file": "black_pepper_healthy.jpg", "crop": "Black Pepper", "disease": "Black Pepper Healthy", "shape": "heart", "type": "healthy"},
    {"file": "black_pepper_quick_wilt.jpg", "crop": "Black Pepper", "disease": "Black Pepper Quick Wilt (Foot Rot)", "shape": "heart", "type": "water_soaked_blight"},
    {"file": "black_pepper_anthracnose.jpg", "crop": "Black Pepper", "disease": "Black Pepper Anthracnose (Pollu)", "shape": "heart", "type": "concentric_blight"}
]


def _leaf_polygon(width, height, shape):
    cx = width // 2
    if shape == "narrow":
        return [
            (cx, 12), (cx + 22, 65), (cx + 28, 135), (cx + 22, 205),
            (cx, 245), (cx - 22, 205), (cx - 28, 135), (cx - 22, 65)
        ], 26
    if shape == "frond":
        return [
            (cx, 14), (cx + 38, 60), (cx + 46, 130), (cx + 36, 205),
            (cx, 244), (cx - 36, 205), (cx - 46, 130), (cx - 38, 60)
        ], 42
    if shape == "heart":
        return [
            (cx, 24), (cx + 75, 55), (cx + 95, 130), (cx + 68, 205),
            (cx, 240), (cx - 68, 205), (cx - 95, 130), (cx - 75, 55)
        ], 72
    if shape == "oval":
        return [
            (cx, 20), (cx + 65, 65), (cx + 78, 132), (cx + 55, 205),
            (cx, 238), (cx - 55, 205), (cx - 78, 132), (cx - 65, 65)
        ], 60
    return [
        (cx, 20), (cx + 80, 70), (cx + 100, 140), (cx + 60, 210),
        (cx, 240), (cx - 60, 210), (cx - 100, 140), (cx - 80, 70)
    ], 65


def draw_leaf(width=256, height=256, shape="broad", lesion_type="healthy"):
    # Base background: neutral off-white lab surface
    img = Image.new("RGB", (width, height), (242, 240, 235))
    draw = ImageDraw.Draw(img)

    leaf_shape, span = _leaf_polygon(width, height, shape)
    cx = width // 2

    # Leaf body color
    if lesion_type == "rust_pustules":
        base_green = (90, 140, 40)
    elif lesion_type == "yellow_frond":
        base_green = (195, 175, 42)
    elif shape == "oval":
        base_green = (34, 108, 42)
    elif shape == "frond":
        base_green = (42, 118, 48)
    else:
        base_green = (46, 125, 50)

    draw.polygon(leaf_shape, fill=base_green)

    # Midrib and lateral veins
    vein_col = (165, 185, 65) if lesion_type == "yellow_frond" else (76, 175, 80)
    draw.line([(cx, 25), (cx, 235)], fill=vein_col, width=4)
    for y in range(60, 210, 30):
        draw.line([(cx, y), (cx + span - 5, y - 15)], fill=vein_col, width=2)
        draw.line([(cx, y), (cx - span + 5, y - 15)], fill=vein_col, width=2)

    np.random.seed(42)
    x_reach = max(14, span - 14)

    if lesion_type == "concentric_blight":
        centers = [(cx - x_reach // 2, 110), (cx + x_reach // 2, 150), (cx - x_reach // 4, 175)]
        for lx, ly in centers:
            for r, col in zip([24, 17, 10, 4], [(139, 69, 19), (101, 67, 33), (62, 39, 35), (38, 24, 21)]):
                draw.ellipse([lx - r, ly - r, lx + r, ly + r], fill=col)
            draw.ellipse([lx - 29, ly - 29, lx + 29, ly + 29], outline=(220, 190, 40), width=3)

    elif lesion_type == "water_soaked_blight":
        for _ in range(12):
            bx = np.random.randint(cx - x_reach, cx + x_reach)
            by = np.random.randint(55, 200)
            rad = np.random.randint(10, 22)
            draw.ellipse([bx - rad, by - rad, bx + rad, by + rad], fill=(44, 53, 34))
        for _ in range(30):
            wx = np.random.randint(cx - x_reach, cx + x_reach)
            wy = np.random.randint(65, 190)
            draw.point((wx, wy), fill=(230, 230, 220))

    elif lesion_type == "dark_specks":
        for _ in range(45):
            sx = np.random.randint(cx - x_reach, cx + x_reach)
            sy = np.random.randint(50, 210)
            draw.ellipse([sx - 5, sy - 5, sx + 5, sy + 5], fill=(235, 210, 50))
            draw.ellipse([sx - 3, sy - 3, sx + 3, sy + 3], fill=(25, 25, 25))

    elif lesion_type == "rust_pustules":
        for _ in range(50):
            rx = np.random.randint(cx - x_reach, cx + x_reach)
            ry = np.random.randint(40, 220)
            draw.ellipse([rx - 3, ry - 7, rx + 3, ry + 7], fill=(184, 80, 20))
            draw.ellipse([rx - 1, ry - 4, rx + 1, ry + 4], fill=(215, 120, 30))

    elif lesion_type == "diamond_blast":
        # Spindle/diamond lesions with gray-white center and brown margin (Rice Leaf Blast)
        for ly in [70, 115, 155, 195]:
            lx = cx + np.random.randint(-x_reach // 2, x_reach // 2 + 1)
            draw.polygon([(lx, ly - 18), (lx + 9, ly), (lx, ly + 18), (lx - 9, ly)], fill=(110, 62, 32))
            draw.polygon([(lx, ly - 12), (lx + 5, ly), (lx, ly + 12), (lx - 5, ly)], fill=(195, 195, 185))

    elif lesion_type == "brown_oval_spot":
        # Oval dark brown spots with yellow halos
        for _ in range(28):
            sx = np.random.randint(cx - x_reach, cx + x_reach)
            sy = np.random.randint(45, 215)
            draw.ellipse([sx - 7, sy - 9, sx + 7, sy + 9], fill=(215, 190, 45))
            draw.ellipse([sx - 5, sy - 7, sx + 5, sy + 7], fill=(95, 52, 24))

    elif lesion_type == "marginal_blight":
        # Wavy straw/yellow marginal blight streaks along leaf edges
        draw.polygon([(cx + 12, 25), (cx + 26, 90), (cx + 28, 165), (cx + 15, 210), (cx + 6, 135)], fill=(218, 202, 108))
        draw.polygon([(cx - 12, 40), (cx - 25, 100), (cx - 26, 175), (cx - 14, 215), (cx - 6, 140)], fill=(212, 195, 98))

    elif lesion_type == "yellow_frond":
        # Progressive yellowing with necrotic brown tips
        draw.polygon([(cx, 14), (cx + 18, 45), (cx - 18, 45)], fill=(120, 78, 30))
        for _ in range(15):
            yx = np.random.randint(cx - x_reach, cx + x_reach)
            yy = np.random.randint(50, 210)
            draw.ellipse([yx - 8, yy - 8, yx + 8, yy + 8], fill=(232, 204, 48))

    elif lesion_type == "orange_rust":
        # Powdery orange-yellow Coffee Leaf Rust spots
        for _ in range(36):
            rx = np.random.randint(cx - x_reach, cx + x_reach)
            ry = np.random.randint(45, 210)
            draw.ellipse([rx - 7, ry - 7, rx + 7, ry + 7], fill=(230, 185, 45))
            draw.ellipse([rx - 5, ry - 5, rx + 5, ry + 5], fill=(224, 115, 22))

    elif lesion_type == "eye_spot":
        # Circular brown spots with light gray center and yellow halo (Coffee Brown Eye Spot)
        for _ in range(18):
            ex = np.random.randint(cx - x_reach, cx + x_reach)
            ey = np.random.randint(50, 205)
            draw.ellipse([ex - 10, ey - 10, ex + 10, ey + 10], fill=(225, 195, 50))
            draw.ellipse([ex - 7, ey - 7, ex + 7, ey + 7], fill=(108, 60, 32))
            draw.ellipse([ex - 3, ey - 3, ex + 3, ey + 3], fill=(200, 198, 190))

    img = img.filter(ImageFilter.SMOOTH_MORE)
    return img


def main():
    print("[*] Generating high-quality leaf sample images for testing...")
    for item in CLASSES:
        img = draw_leaf(width=256, height=256, shape=item["shape"], lesion_type=item["type"])
        out_path = os.path.join(OUTPUT_DIR, item["file"])
        img.save(out_path, quality=95)
        print(f"  [+] Created: {item['file']} -> {item['crop']} - {item['disease']}")

    print(f"\n[SUCCESS] All {len(CLASSES)} test sample images saved to '{OUTPUT_DIR}'!")


if __name__ == "__main__":
    main()

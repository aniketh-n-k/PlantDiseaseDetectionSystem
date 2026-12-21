"""
CLI Test Script for AI Prediction
=================================
Tests prediction directly or against the running Flask API.
Usage:
    python test_predict.py [path_to_image]
"""

import sys
import os
import requests

def test_api(image_path):
    url = "http://127.0.0.1:5000/predict"
    if not os.path.exists(image_path):
        print(f"[ERROR] File '{image_path}' does not exist.")
        return

    print(f"[*] Testing prediction for: {image_path}")
    with open(image_path, "rb") as f:
        files = {"file": (os.path.basename(image_path), f, "image/jpeg")}
        try:
            resp = requests.post(url, files=files)
            print(f"[+] HTTP Status: {resp.status_code}")
            print(f"[+] Result:\n{resp.json()}")
        except Exception as e:
            print(f"[ERROR] Could not connect to {url}: {e}")

if __name__ == "__main__":
    default_img = os.path.join(os.path.dirname(__file__), "sample_images", "tomato_early_blight.jpg")
    img = sys.argv[1] if len(sys.argv) > 1 else default_img
    test_api(img)

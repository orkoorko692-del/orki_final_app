#!/bin/bash

# ১. নতুন ব্যাকগ্রাউন্ড ছবিটা প্রজেক্টের অ্যাসেট ফোল্ডারে কপি করা
# (তোমার ফোনের স্টোরেজ অ্যাক্সেস ঠিক থাকলে এটি কাজ করবে)
cp ~/storage/downloads/"Folder 1"/room_default_bg.png assets/room_default_bg.png

# যদি উপরের কমান্ডে এরর দেয় (ফোল্ডারে স্পেস থাকার কারণে), তবে এটি দাও:
# cp ~/storage/downloads/Folder\ 1/room_default_bg.png assets/room_default_bg.png

echo "New background image copied to assets folder."

# ২. গিটহাবে পুশ করা
echo "Pushing changes to GitHub..."
git add .
git commit -m "Updated room background image to new premium theme"
git push origin main

echo "Done! Check GitHub Actions for the new build."

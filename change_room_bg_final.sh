#!/bin/bash

# ১. চেক করা নতুন ছবিটা ডাউনলোড ফোল্ডারে আছে কি না
echo "Checking if new background exists in Downloads..."
ls -l ~/storage/downloads/room_default_bg.png

# ২. নতুন ছবিটা assets ফোল্ডারে কপি করা (পুরনো ছবিটার ওপর রিপ্লেস করে)
echo "Copying new background to assets..."
cp ~/storage/downloads/room_default_bg.png assets/room_default_bg.png

# ৩. চেক করা ছবিটা প্রজেক্টে কপি হয়েছে কি না (সাইজ মিলিয়ে দেখা)
echo "Checking assets folder (Size should match the new image)..."
ls -l assets/room_default_bg.png

# ৪. গিটহাবে পুশ করা
echo "Pushing to GitHub..."
git add .
git commit -m "Changed room background theme to new custom image from Downloads"
git push origin main

echo "Done! Check GitHub Actions."

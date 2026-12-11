import shutil
import os

downloads_dir = os.path.expanduser('~/storage/downloads/')
assets_dir = 'assets/'

for i in range(11, 28):
    src_file = os.path.join(downloads_dir, f'lottie ({i}).json')
    dest_file = os.path.join(assets_dir, f'emoji{i}.json')
    
    if os.path.exists(src_file):
        shutil.copy(src_file, dest_file)
        print(f"✅ Copied lottie ({i}).json to emoji{i}.json")
    else:
        print(f"❌ File not found: {src_file}")

print("✅ All done!")

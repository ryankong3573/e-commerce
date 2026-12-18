import kagglehub
import shutil
import os

raw_dir = "/home/ryank/ecommerce/raw_data"
os.makedirs(raw_dir, exist_ok=True)

# Downloads all CSVs to kagglehub's cache folder
cache_path = kagglehub.dataset_download("olistbr/brazilian-ecommerce")

# Copy each CSV into your raw_data folder
for name in os.listdir(cache_path):
    if name.endswith(".csv"):
        shutil.copy(os.path.join(cache_path, name), raw_dir)

print(os.listdir(raw_dir))


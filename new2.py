import shutil

def check_disk(path, min_gb):
    total, used, free = shutil.disk_usage(path)
    free_gb = free // (1024 ** 3)
    if free_gb < min_gb:
        print(path, "-", free_gb, "GB free - WARNING")
    else:
        print(path, "-", free_gb, "GB free - OK")

drives = ["C:\\", "D:\\"]

for drive in drives:
    try:
        check_disk(drive, 20)
    except FileNotFoundError:
        print(drive, "- not found")
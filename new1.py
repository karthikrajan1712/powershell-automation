import shutil

total, used, free = shutil.disk_usage("C:\\")
free_gb = free // (1024 ** 3)

print("Free space on C: is", free_gb, "GB")

if free_gb < 20:
    print("Warning: low disk space")
else:
    print("Disk space OK")
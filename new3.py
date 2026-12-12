import psutil

def check_system(cpu_limit, mem_limit):
    cpu = psutil.cpu_percent(interval=1)
    mem = psutil.virtual_memory().percent

    print("CPU usage:", cpu, "%")
    print("Memory usage:", mem, "%")

    if cpu > cpu_limit:
        print("WARNING: CPU is high")
    if mem > mem_limit:
        print("WARNING: Memory is high")

check_system(80, 85)
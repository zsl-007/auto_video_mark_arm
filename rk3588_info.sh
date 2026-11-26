
#!/bin/bash

echo "========== 1. 系统信息 =========="
uname -a
cat /etc/os-release
echo "系统架构："
uname -m
dpkg --print-architecture 2>/dev/null

echo ""
echo "========== 2. CPU 信息 =========="
lscpu
echo ""
cat /proc/cpuinfo | head -80

echo ""
echo "========== 3. RK3588 芯片信息 =========="
for f in /proc/device-tree/model /sys/firmware/devicetree/base/model; do
    if [ -f "$f" ]; then
        echo "设备型号："
        tr '\0' '\n' < "$f"
    fi
done

echo ""
echo "========== 4. GPU 信息 =========="
ls -l /dev/dri/ 2>/dev/null
ls -l /dev/mali* 2>/dev/null
lsmod | grep -Ei 'mali|panthor|panfrost|rknpu|nvidia'

echo ""
echo "GPU 驱动信息："
for f in /sys/class/misc/mali0/device/uevent \
         /sys/kernel/debug/mali0/gpuinfo \
         /sys/devices/platform/fb000000.gpu/uevent; do
    if [ -f "$f" ]; then
        cat "$f" 2>/dev/null
    fi
done

echo ""
echo "========== 5. NPU 信息 =========="
ls -l /dev/rknpu* 2>/dev/null
ls -l /sys/class/devfreq/ 2>/dev/null
dmesg 2>/dev/null | grep -Ei 'rknpu|npu|mali' | tail -50

echo ""
echo "========== 6. 内存信息 =========="
free -h
cat /proc/meminfo | head -20

echo ""
echo "========== 7. 存储信息 =========="
lsblk
df -h
df -i

echo ""
echo "========== 8. PCIe 设备 =========="
lspci -nn 2>/dev/null

echo ""
echo "========== 9. 视频编解码器 =========="
which ffmpeg
ffmpeg -version 2>/dev/null | head -10
ffmpeg -hide_banner -hwaccels 2>/dev/null
ffmpeg -hide_banner -encoders 2>/dev/null | grep -Ei '264|265|rkmpp|v4l2'
ffmpeg -hide_banner -decoders 2>/dev/null | grep -Ei '264|265|rkmpp|v4l2' | head -40

echo ""
echo "========== 10. Docker 信息 =========="
docker version
docker info 2>/dev/null | grep -Ei 'Architecture|OSType|Runtimes|Default Runtime'
docker images

echo ""
echo "========== 11. NVIDIA 信息（如果存在） =========="
nvidia-smi 2>&1
nvidia-ctk --version 2>&1

echo ""
echo "========== 12. Python 信息 =========="
python3 --version
python3 -m pip --version
python3 -c "import torch; print('Torch:',torch.__version__); print('CUDA:',torch.cuda.is_available())" 2>&1

echo ""
echo "========== 13. 内核和驱动 =========="
uname -r
lsmod | head -60

echo ""
echo "========== 14. USB 及外接设备 =========="
lsusb 2>/dev/null

echo ""
echo "========== 信息采集完成 =========="

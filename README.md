# Debain_Setup

# Freezing Screen

It's a good idea to turn off Automatic Screen Blank because it freezes the window.
<img src="README_media/media/image1.png" style="width:7.0in;height:5.0in" />

# Routine Package & Point-Release Updates

## 1. Refresh the package list so APT knows about the latest versions and security fixes:bash
```bash
sudo apt update
```

## 2. Preview available updates (optional):bash
```bash
apt list --upgradable
```

## 3. Install updated packages without removing existing software:bash
```bash
sudo apt upgrade
```

## 4. Apply dependency or kernel transitions if apt upgrade holds any packages back (as noted by one commenter on Reddit (r/debian), Debian delivers kernel updates as standard packages through apt):bash
```bash
sudo apt full-upgrade
```

## 5. Remove unused dependencies and cached .deb files:bash
```bash
sudo apt autoremove && sudo apt clean
```

## 6. Reboot if a new kernel or core library was installed, then confirm your current version (13.8 is the latest point release of trixie):bash
```bash
sudo reboot
```

```bash
cat /etc/os-release
```

# Backup .bashrc

To make a backup of /home/john/.bashrc on Debian, run:
```bash
cp /home/john/.bashrc /home/john/.bashrc.bak
```
Verify the backup
```bash
ls -l /home/john/.bashrc*
```
Restore the backup if needed
```bash
cp /home/john/.bashrc.bak /home/john/.bashrc
```

You should see:
- .bashrc — original configuration
- .bashrc.bak — backup copy

# Fire Fox
You can log in to your account to sync your browser across different virtual machines.
<img src="README_media/media/image2.png" style="width:7.0in;height:5.0in" />

I always set a background picture so I can tell which virtual machine I'm using at a glance.
<img src="README_media/media/image3.png" style="width:7.0in;height:5.0in" />


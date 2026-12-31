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

# Common Problem

## Kafka

The file now explains each part of the prompt, how Kafka picks Java, how to fix a wrong or old version, and how to start Kafka 4.x. 

### Running Kafka when the prompt shows `(base)`

```text
(base) john@debian:~$
```

#### What it means

| Part | Meaning |
|---|---|
| `(base)` | The Conda environment that is currently active |
| `john` | Your user name |
| `debian` | The computer's name |
| `~` | You are in your home directory |
| `$` | You are a regular user, not root |

The `(base)` prefix comes from Anaconda/Conda automatically activating its `base` environment. It is not an error, and it does not come from Java or Kafka. You can run Kafka with it showing.

#### When it can cause trouble

Kafka runs on Java. Activating a Conda environment puts that environment's programs first on your `PATH`. If Java is installed in `base`, Kafka may use it instead of Debian's Java. Some Conda Java packages also set `JAVA_HOME`.

Kafka's startup scripts choose Java in this order:

1. `$JAVA_HOME/bin/java`, if `JAVA_HOME` is set
2. Otherwise, the first `java` found on `PATH`

#### Step 1: Check which Java is used

```bash
which java
java -version
echo "$JAVA_HOME"
```

A path containing `anaconda3` or `miniconda3` means the Java comes from Conda. A path under `/usr/lib/jvm` or `/usr/bin` usually means it is Debian's Java. If `JAVA_HOME` is set, check that version too:

```bash
"$JAVA_HOME/bin/java" -version
```

Kafka 4.x brokers require Java 17 or later. An older version typically fails with `UnsupportedClassVersionError`.

#### Step 2: Fix it, if the Java is wrong

Leave Conda for this terminal:

```bash
conda deactivate
java -version
```

If Java is missing or still too old, install Debian's default JDK and point Kafka to it:

```bash
sudo apt update
sudo apt install default-jdk
export JAVA_HOME=/usr/lib/jvm/default-java
"$JAVA_HOME/bin/java" -version
```

The `export` line lasts only for the current terminal. To keep it, add it to `~/.bashrc`. This also affects other Java programs you run from your terminal.

#### Step 3: Start Kafka

For a new single-node Kafka 4.x setup, run these from the Kafka folder. The first two commands are for first-time setup only.

```bash
KAFKA_CLUSTER_ID="$(bin/kafka-storage.sh random-uuid)"
bin/kafka-storage.sh format --standalone -t "$KAFKA_CLUSTER_ID" -c config/server.properties
bin/kafka-server-start.sh config/server.properties
```

#### Optional: Stop `(base)` from appearing

```bash
conda config --set auto_activate_base false
```

Open a new terminal to apply it. Conda stays installed, and `conda activate base` turns the environment on when you need it.

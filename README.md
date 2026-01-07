# **🚀 Flarum Dev Environment on Firebase Studio**

Welcome to your fully configured, automated workspace for building, testing, and upgrading Flarum extensions. Tailored for [Firebase Studio](https://studio.firebase.google.com/), this environment leverages Nix to give you a powerful, reproducible setup out of the box.

## **✨ Features**

* **🛠️ Ready-to-Code Environment:** Powered by dev.nix with PHP 8.3, Node.js v20, Composer v2, and MySQL 8.0.  
* **🐛 Xdebug Pre-Configured:** Step-debugging works immediately—no configuration headaches.  
* **📦 Automated Installer:** setup.sh handles downloading Flarum and setting up the database in seconds.  
* **🔧 Smart Post-Install:** Automatically fixes URL issues, enables debug mode, and configures local extension paths.  
* **⏰ Built-in Scheduler:** A simulated cron job runs in the background to handle scheduled tasks.  
* **⌨️ Flarum CLI Ready:** Includes both `fl1` (v2) and `fl2` (v3) for managing extensions.

## **⚡ Step-by-Step Workflow**

### **1️⃣ Initial Setup**

Run the setup script to download Flarum and create your database.

```bash
./scripts/setup.sh
```

**Options:**

* \--version stable : Install latest stable release.  
* \--version v1.8.1 : Install a specific version. (Refer to [Packagist](https://packagist.org/packages/flarum/flarum) for versions)

### **2️⃣ Web Installer**

Open the **Preview** tab. You will see the Flarum installation wizard. Use these credentials:

* **MySQL Host:** 127.0.0.1  
* **MySQL Database:** flarum  
* **MySQL Username:** root  
* **MySQL Password:** *(may leave empty if you want)*

### **3️⃣ Post-Install (Crucial\!)**

After the web installer finishes, run this script to fix the environment URL and install developer tools:

```bash
./scripts/post-install.sh
```

### **4️⃣ Start Developing**

You are ready to go\!

* **Extensions:** Clone your extensions into the dev/ directory and open the folder in the IDE (New Window). Composer is already configured to load them.  
* **CLI Tools:**  
  * Use fl1 for **Flarum \< 2.0**  
  * Use fl2 for **Flarum 2.0+**

## **📜 Included Scripts**

| Script | Description |
| :---- | :---- |
| scripts/setup.sh | 📥 Installs Flarum & creates DB. Run this first. |
| scripts/post-install.sh | 🔧 Fixes config, installs tools & CLI. Run after web install. |
| scripts/reinstall.sh | 🧨 **Destructive.** Wipes files & DB for a clean slate. |
| scripts/scheduler.sh | ⏰ **Auto-runs.** Simulates cron but run every minute instead of every seconds by default. |

*Tip: Add \--help to any script to see available options.*

## **🐞 Debugging with Xdebug**

1. Set a **breakpoint** (red dot) in your PHP code.  
2. Go to the **"Run and Debug"** panel.  
3. Select **"Listen for Xdebug"** and hit Play ▶️.  
4. Refresh your preview. The debugger will pause at your breakpoint\!
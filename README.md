
# ⚡ Rimel Pterodactyl Installer

A modular installation toolkit for **Pterodactyl Panel** administrators, maintained by **RimelGaming**.

Rimel Pterodactyl Installer provides an interactive menu to install Blueprint Framework and manage Blueprint addons directly from your VPS.

---

## 🚀 Quick Installation

Run this command on your VPS:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/RimelGaming/pterodactyl-installer/main/installer.sh)
```

The installer will automatically display an interactive menu.

---

## 📦 Available Modules

### 1. Blueprint Framework

Installs the Blueprint Framework on an existing Pterodactyl Panel installation.

**Features:**
- Automatic dependency installation.
- Node.js and Yarn setup.
- Blueprint Framework download.
- Blueprint configuration.
- Interactive installation process.

### 2. Blueprint Addon Manager

Provides an interactive menu for downloading and installing Blueprint addons directly from this repository.

**Currently available addons:**

| Addon | Filename |
|---|---|
| Nebula | `nebula.blueprint` |
| MCPlugins | `mcplugins.blueprint` |
| MCLogs | `mclogs.blueprint` |

More addons may be added in future updates.

---

## 📁 Repository Structure

```text
pterodactyl-installer/
│
├── installer.sh
│
├── modules/
│   ├── blueprint.sh
│   └── addon.sh
│
├── assets/
│   ├── nebula.blueprint
│   ├── mcplugins.blueprint
│   └── mclogs.blueprint
│
└── README.md
```

---

## ⚙️ Requirements

- Ubuntu or Debian (depending on the module).
- Root access.
- Existing Pterodactyl Panel.
- Internet connection.
- `curl` and `unzip`.
- Node.js and Yarn (for Blueprint installation).

---

## 🛠️ How It Works

1. Execute the main installer using the installation command.
2. Select an available module from the interactive menu.
3. The installer downloads the selected module from GitHub.
4. The selected module handles its own installation process.
5. Return to the main menu and select another module if needed.

---

## ➕ Adding More Blueprint Addons

You can expand the addon collection by adding new `.blueprint` files to the `assets/` directory.

Example:

```text
assets/
├── nebula.blueprint
├── mcplugins.blueprint
├── mclogs.blueprint
└── your-addon.blueprint
```

Add the corresponding menu option inside `modules/addon.sh` to make the new addon available.

---

## 🔒 Security

- Always review installation scripts before execution.
- Back up your Pterodactyl Panel files and database.
- Only install Blueprint addons from trusted sources.
- Do not execute scripts from repositories you do not trust.

---

## ⚠️ Disclaimer

- This is an independent community project.
- It is not affiliated with or endorsed by Pterodactyl or Blueprint Framework.
- The maintainer is not responsible for damage caused by third-party addons or modifications.
- Always test modifications before applying them to production servers.

---

## 👨‍💻 Maintainer

**RimelGaming**

- GitHub: https://github.com/RimelGaming
- Repository: https://github.com/RimelGaming/pterodactyl-installer

---

<p align="center">
  <b>Built with ❤️ by RimelGaming</b>
  <br>
  Making Pterodactyl administration easier, one module at a time.
</p>

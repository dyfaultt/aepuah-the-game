# Join a friend in AEPUAH!

Mac and Windows players can share a room. Connect to the same trusted Wi-Fi or wired network. Ask the host which version everyone is playing before you download.

- **LAN 7 / FULL CITY** includes Dylan M’s Quick Hacks and Codex Overdrive. Use [the same source revision](../README.md#run-the-source) or [matching builds](../README.md#lan-builds) on every computer. Check the version in the top right of **Play With Friends**.
- **[LAN 4](https://github.com/dyfaultt/aepuah-the-game/releases/tag/v0.16.1-lan.4)** is the earlier fountain arena release. Use these downloads only for LAN 4 rooms. [Download for Mac](https://github.com/dyfaultt/aepuah-the-game/releases/download/v0.16.1-lan.4/AEPUAH-Four-Player-LAN-macOS.zip) · [Download for Windows x64](https://github.com/dyfaultt/aepuah-the-game/releases/download/v0.16.1-lan.4/AEPUAH-Four-Player-LAN-Windows-x64.zip)

## Open the game

- **Mac** · Unzip and open **AEPUAH! Four Player LAN.app**. Allow local network access if prompted.
- **Windows** · Right-click the ZIP, choose **Extract All**, then open **AEPUAH-Four-Player-LAN.exe**. Keep the `.pck` file beside it.
- **Source or Vibe Coder** · Press **L** on the roster to open **Play With Friends**.

## Join the room

1. Ask the [host](../README.md#lan-play) for the **ORANGE** room name. If you accidentally started your own empty room, press **Esc** to close it.
2. On **Play With Friends**, find the room under **Nearby Games**. Use **←** and **→** if several appear. Click the yellow **Join** button or press **Enter**. [Room missing?](#join-by-address)
3. Check the room name at the top and look for **YOU** on your fighter. Click an open portrait or press **1–4** to switch. Press **Space** once to **Ready Up**. A second press unlocks your pick.

Check the connected and **Ready** counts. Wait for every friend to join before you ready up. The countdown starts once everyone in the room is ready and loaded, even with fewer than four players.

![LAN 4 lobby with two players connected and one ready](lan-lobby.png)

## Join by address

1. Ask the host for the **Manual join address** under the room name at the bottom left of their screen.
2. Press **J** for **Join by Address**. Type only the host's IP address and press **Enter**. Leave out the room name and port.
3. Confirm the room name, pick a fighter and press **Space**.

| Example on the host's screen | Where to use it |
| --- | --- |
| **ORANGE 245** | Find this name under **Nearby Games**. |
| **192.0.2.10** | Enter your host's own number in **Join by Address**. |

## Check network access

For **Search unavailable** or **Can't reach that room**, check both the host and guest.

- **Mac** · Open **System Settings → Privacy & Security → [Local Network](https://support.apple.com/guide/mac-help/mchla4f49138/mac)**. Enable the app you opened, such as **AEPUAH! Four Player LAN**, **AEPUAH! The Vibe Coder** or Godot for a source run. If it's missing and there's a **+** button, use it to add the app. Quit and reopen the game.
- **Windows** · Open **Windows Security → Firewall & network protection → [Allow an app through firewall](https://support.microsoft.com/en-us/windows/security/windows-security/firewall-and-network-protection-in-the-windows-security-app)**. Check the LAN game is allowed on your trusted **Private** network. Keep the firewall on.
- **Still stuck?** Guest Wi-Fi can block direct connections between laptops. Try a shared home network. If the host restarted, ask for the new room name and current address.

**Room full** means all four spots are taken. You can join when the host is in the lobby with a spot open.

[Controls and Dylan J's opening](../README.md#lan-play) · [Match rules](MATCH_RULES.md#lan-play)

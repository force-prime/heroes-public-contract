# Game Contract Deployment Guide

This guide explains how to install dependencies, configure the environment, and deploy the game contract.

---

## 1. Install Dojo

Follow the official installation instructions:  
👉 [Dojo Installation Guide](https://dojoengine.org/installation)

---

## 2. Install Slot

Follow the official documentation:  
👉 [Slot Getting Started](https://docs.cartridge.gg/slot/getting-started)

---

## 3. Configure RPC URL

Update the `rpc_url` field in your configuration file `dojo_dev.toml` to point to the **Slot Katana address**.

```toml
# Example: dojo_dev.toml
rpc_url = "http://localhost:5050"  # replace with Slot Katana address
```

## 4. Build and Deploy World

Run the following commands:

```bash
sozo build
sozo migrate
```

Ensure that you have the necessary permissions and that the contract is compatible with the Slot Katana network.

## 5. Register Your Deployment

Fill out the form at [this link](https://docs.google.com/forms/d/e/1FAIpQLSc7J_HI9WjVxInLAydsHkX2tzzL7nt_jvFYVkw9WQHrYnhifw/viewform?usp=dialog) with the following information:

- Email address (we will send you everything needed for the game)
- Katana address
- World ID
- Test account address & private key
- Your map_id

After you submit the form, we will prepare a **custom game client link** that supports your map.  
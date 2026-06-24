# Partner Setup Guide: Using Nexus Proxy Repositories

## Overview
Your partner will create a new Laravel project and configure it to use your Nexus proxy repositories (Composer, npm, Maven).

## Prerequisites
- Your Nexus instance is running and accessible
- Your Nexus public URL (e.g., `http://your-server:8085` or ngrok URL)
- Partner has `composer` and `npm` installed locally

## Steps for Your Partner

### 1. Create a New Laravel Project
```bash
composer create-project laravel/laravel my-project
cd my-project
```

### 2. Get the Configuration Script
Download or receive the `apply-to-your-laravel.sh` script from you, or copy it to their project:
```bash
# From your partner-template folder:
cp /path/to/partner-template/apply-to-your-laravel.sh ./
```

### 3. Set the Nexus Public URL
Export the Nexus base URL (without trailing slash):
```bash
export NEXUS_PUBLIC_BASE='http://your-nexus-server:8085'
# Or if using ngrok:
export NEXUS_PUBLIC_BASE='https://your-ngrok-url.ngrok.io'
```

### 4. Run the Configuration Script
```bash
bash apply-to-your-laravel.sh
```

This will:
- Disable packagist.org
- Add your Nexus Composer proxy as the primary repository
- Create `.npmrc` to use your Nexus npm proxy
- Disable strict SSL (for self-signed certs if needed)

### 5. Install Dependencies
```bash
composer install
npm install
```

## What Gets Configured

### Composer (composer.json)
- `packagist.org` → disabled
- `nexus-composer` → points to your Nexus Composer proxy repository

### npm (.npmrc)
- Registry → points to your Nexus npm proxy repository

## Environment Variables

| Variable | Purpose | Example |
|----------|---------|---------|
| `NEXUS_PUBLIC_BASE` | Base URL of Nexus (required) | `http://192.168.1.100:8085` |
| `COMPOSER_REPO` | Composer proxy repo name (optional, defaults to `composer-proxy-laiheng`) | `composer-proxy-custom` |
| `NPM_REPO` | npm proxy repo name (optional, defaults to `npm-proxy-laiheng`) | `npm-proxy-custom` |

## Troubleshooting

### "Connection refused"
- Check that Nexus is running: `docker ps \| grep nexus3`
- Verify the `NEXUS_PUBLIC_BASE` URL is correct and accessible from partner's machine

### Composer packages not found
- Ensure proxy repositories were created on your Nexus
- Run `./create-proxy-repos.sh` with correct `NEXUS_PASS` if not yet done

### SSL certificate errors
- The script disables `secure-http` in Composer and sets `strict-ssl=false` for npm
- For production, use proper certificates

## Network Access

For partner on different machine/network:
- **Local Network**: Use your internal IP: `http://192.168.1.X:8085`
- **Remote Access**: Use ngrok tunnel:
  ```bash
  ngrok http 8085
  # Then use the forwarding URL from ngrok
  export NEXUS_PUBLIC_BASE='https://your-ngrok-hash.ngrok.io'
  ```

## Support Files
- `apply-to-your-laravel.sh` - Configuration script (run in Laravel project root)
- `create-proxy-repos.sh` - Creates proxy repos on Nexus (run once on your machine)
- `read-admin-password.sh` - Retrieves or displays Nexus admin password

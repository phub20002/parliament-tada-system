# Auto-Deployment Setup Guide

## 🚀 Method 1: GitHub Actions (Recommended - Free)

### Step 1: Initialize Git Repository
```powershell
cd c:\Users\karma\Desktop\parliament_tada_system
git init
git add .
git commit -m "Initial commit"
```

### Step 2: Push to GitHub
1. Create a new repository on [GitHub.com](https://github.com/new)
2. Name it `parliament-tada-system`
3. Run these commands:
```powershell
git remote add origin https://github.com/YOUR_USERNAME/parliament-tada-system.git
git branch -M main
git push -u origin main
```

### Step 3: Add Firebase Credentials
1. Go to: https://github.com/YOUR_USERNAME/parliament-tada-system/settings/secrets/actions
2. Click "New repository secret"
3. Create secret `FIREBASE_SERVICE_ACCOUNT`:
   - Run: `firebase init --export-service-account=./sa-key.json`
   - Copy the JSON content into the secret
   
### Step 4: Automatic Deployment Enabled ✅
From now on:
- Every time you push changes to GitHub, they **auto-deploy** to Firebase
- Workflow: Make changes → Commit → `git push` → Automatically deployed!

---

## 🚀 Method 2: Vercel (Even Simpler)

### Step 1: Install Vercel CLI
```powershell
npm install -g vercel
```

### Step 2: Deploy Initial Version
```powershell
cd c:\Users\karma\Desktop\parliament_tada_system
vercel --prod
```

### Step 3: Connect to GitHub
1. Go to [Vercel Dashboard](https://vercel.com/dashboard)
2. Import your GitHub repository
3. Set build command: `flutter build web --release`
4. Set output folder: `build/web`
5. Done! Auto-deploys on every push

---

## 🚀 Method 3: Firebase + Local Watcher (Quickest Setup)

### One-time Setup:
```powershell
npm install -g nodemon
```

### Create Auto-Deploy Script
Create file: `.deployscript.ps1`
```powershell
nodemon --watch lib --watch pubspec.yaml --exec "flutter build web --release && firebase deploy"
```

### Run Once, Auto-Updates Forever:
```powershell
.\.deployscript.ps1
```

---

## 📊 Comparison

| Method | Setup Time | Cost | Auto-Deploy | Best For |
|--------|-----------|------|-------------|----------|
| GitHub Actions | 10 mins | Free | ✅ Git push | Professional |
| Vercel | 5 mins | Free | ✅ Git push | Quick setup |
| Local Watcher | 2 mins | Free | ✅ File change | Development |

---

## ✅ Quick Start (I Recommend This):

1. **Install Git** (if not already): https://git-scm.com/download/win
2. **Run These Commands:**
```powershell
cd c:\Users\karma\Desktop\parliament_tada_system
git init
git add .
git commit -m "Parliament TADA System"
```

3. **Create GitHub account** (free): https://github.com/signup

4. **Push to GitHub & Enable Auto-Deploy:** Follow Method 1 above

5. **From now on - Your workflow is:**
```
✏️ Make changes locally
💾 Save files (Ctrl+S)
📤 Commit & Push:
   git add .
   git commit -m "Your change description"
   git push
🚀 Automatically deployed in 2-3 minutes!
```

---

## 🔄 How It Works

```
Your Computer
    ↓ (git push)
GitHub Repository
    ↓ (Trigger Workflow)
GitHub Actions
    ↓ (Build & Deploy)
Firebase Hosting
    ↓ (Live Update)
Your Website 🎉
```

---

## Need Help?
- Firebase Service Account: `firebase init --export-service-account=sa-key.json`
- GitHub Setup: https://docs.github.com/en/get-started/quickstart
- Vercel Docs: https://vercel.com/docs/concepts/deployments/overview

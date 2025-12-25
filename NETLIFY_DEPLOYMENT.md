# 🚀 Netlify Deployment - Güncel Rehber

## ⚠️ Önemli Not
Netlify'da Flutter SDK yüklü olmadığı için **yerel makinenizde build yapıp** sonucu deploy etmeniz gerekiyor.

## 📋 Deployment Adımları

### 1️⃣ Yerel Build Yapın

```bash
# Temiz build
flutter clean
flutter pub get
flutter build web --release
```

### 2️⃣ Netlify'a Deploy Edin

#### Seçenek A: Netlify CLI (Önerilen)

```bash
# Netlify CLI yükle (ilk kez)
npm install -g netlify-cli

# Login ol
netlify login

# Deploy et
netlify deploy --prod --dir=build/web
```

#### Seçenek B: Otomatik Script

```bash
./deploy-netlify.sh
```

#### Seçenek C: Drag & Drop

1. Build yapın: `flutter build web --release`
2. https://app.netlify.com/drop adresine gidin
3. `build/web` klasörünü sürükleyip bırakın

## 🔄 Otomatik Deployment (GitHub Actions)

GitHub Actions ile her push'ta otomatik deploy için `.github/workflows/netlify.yml` dosyası oluşturun:

```yaml
name: Deploy to Netlify

on:
  push:
    branches: [ main ]

jobs:
  deploy:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: 'stable'
    
    - name: Install dependencies
      run: flutter pub get
    
    - name: Build web
      run: flutter build web --release
    
    - name: Deploy to Netlify
      uses: nwtgck/actions-netlify@v2.0
      with:
        publish-dir: './build/web'
        production-branch: main
        github-token: ${{ secrets.GITHUB_TOKEN }}
        deploy-message: "Deploy from GitHub Actions"
      env:
        NETLIFY_AUTH_TOKEN: ${{ secrets.NETLIFY_AUTH_TOKEN }}
        NETLIFY_SITE_ID: ${{ secrets.NETLIFY_SITE_ID }}
```

**Secrets Ekleme:**
1. GitHub repo > Settings > Secrets and variables > Actions
2. `NETLIFY_AUTH_TOKEN`: Netlify'dan alın (User Settings > Applications > Personal access tokens)
3. `NETLIFY_SITE_ID`: Netlify site settings'den alın

## 🎯 Hızlı Komutlar

```bash
# Tek komutla build ve deploy
./deploy-netlify.sh

# Manuel build
flutter build web --release

# Manuel deploy
netlify deploy --prod --dir=build/web

# Preview deploy (test için)
netlify deploy --dir=build/web
```

## 🐛 Sorun Giderme

### Build Hatası
```bash
flutter clean
rm -rf build/
flutter pub get
flutter build web --release
```

### Netlify CLI Bulunamadı
```bash
npm install -g netlify-cli
netlify login
```

### Site ID Bulunamadı
```bash
# İlk deploy için
netlify deploy --dir=build/web

# Production deploy
netlify deploy --prod --dir=build/web
```

## 📊 Build Boyutu Optimizasyonu

```bash
# Icon tree-shaking ile
flutter build web --release --tree-shake-icons

# Dart2JS optimizasyonu
flutter build web --release --dart2js-optimization=O4

# Source maps olmadan (daha küçük)
flutter build web --release --source-maps=false
```

## ✅ Deployment Checklist

- [ ] `flutter build web --release` başarılı
- [ ] `build/web` klasörü oluştu
- [ ] `build/web/_redirects` dosyası var
- [ ] Netlify CLI yüklü ve login yapıldı
- [ ] `netlify deploy --prod --dir=build/web` çalıştırıldı
- [ ] Deploy URL'i test edildi
- [ ] Firebase bağlantısı çalışıyor
- [ ] Google Sign-In test edildi

## 🔗 Faydalı Linkler

- [Netlify CLI Docs](https://cli.netlify.com/)
- [Flutter Web Deployment](https://docs.flutter.dev/deployment/web)
- [GitHub Actions for Flutter](https://github.com/marketplace/actions/flutter-action)

---

**Not**: Her değişiklikten sonra yeni build yapıp deploy etmeyi unutmayın! 🚀

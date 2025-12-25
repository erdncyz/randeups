# 🚀 Netlify'a Hızlı Deploy

## ⚠️ Önemli: Yerel Build Gerekli
Netlify'da Flutter SDK olmadığı için **yerel makinenizde build yapıp** deploy etmelisiniz.

## Yöntem 1: Otomatik Script (En Kolay) ⚡

```bash
./deploy-netlify.sh
```

Bu script:
- ✅ Flutter clean yapar
- ✅ Dependencies yükler
- ✅ Web build yapar
- ✅ Netlify'a deploy eder (CLI varsa)

## Yöntem 2: Manuel Komutlar 🔧

```bash
# 1. Build yap
flutter clean
flutter pub get
flutter build web --release

# 2. Netlify CLI ile deploy
netlify deploy --prod --dir=build/web
```

## Yöntem 3: Netlify Dashboard (Drag & Drop) 🖱️

```bash
# 1. Build yap
flutter build web --release
```

2. https://app.netlify.com/drop adresine gidin
3. `build/web` klasörünü sürükleyip bırakın

## Yöntem 4: GitHub Actions (Otomatik) 🔄

### Kurulum (Bir Kez)

1. **Netlify Auth Token Alın**
   - https://app.netlify.com/user/applications
   - "New access token" oluşturun
   - Token'ı kopyalayın

2. **Netlify Site ID Alın**
   - Netlify Dashboard > Site settings
   - Site ID'yi kopyalayın

3. **GitHub Secrets Ekleyin**
   - GitHub repo > Settings > Secrets and variables > Actions
   - "New repository secret" butonuna tıklayın
   - `NETLIFY_AUTH_TOKEN`: Token'ınızı yapıştırın
   - `NETLIFY_SITE_ID`: Site ID'nizi yapıştırın

### Kullanım

Artık her `git push` yaptığınızda otomatik deploy olacak! 🎉

```bash
git add .
git commit -m "Değişiklikler"
git push origin main
```

GitHub Actions otomatik olarak:
- ✅ Flutter build yapacak
- ✅ Netlify'a deploy edecek
- ✅ Deploy URL'ini commit'e yorum olarak ekleyecek

## 📋 İlk Deployment İçin

### 1. Netlify CLI Yükle

```bash
npm install -g netlify-cli
```

### 2. Login Ol

```bash
netlify login
```

### 3. Deploy Et

```bash
# İlk deploy (site oluşturur)
./deploy-netlify.sh

# Veya manuel
flutter build web --release
netlify deploy --prod --dir=build/web
```

## 🎯 Hızlı Komutlar

```bash
# Tek komutla build ve deploy
./deploy-netlify.sh

# Sadece build
flutter build web --release

# Sadece deploy (build sonrası)
netlify deploy --prod --dir=build/web

# Preview deploy (test için)
netlify deploy --dir=build/web
```

## 📦 Oluşturulan Dosyalar

- ✅ `netlify.toml` - Netlify yapılandırması
- ✅ `web/_redirects` - SPA routing
- ✅ `deploy-netlify.sh` - Otomatik deployment script
- ✅ `.github/workflows/netlify-deploy.yml` - GitHub Actions
- ✅ `.nvmrc` - Node.js versiyon belirteci

## 🎉 Deploy Sonrası

Deploy tamamlandıktan sonra:
1. ✅ Site URL'ini test edin
2. ✅ Tüm sayfaların çalıştığını kontrol edin
3. ✅ Firebase bağlantısını test edin
4. ✅ Google Sign-In'i test edin
5. ✅ Responsive tasarımı kontrol edin

## 🐛 Sorun Giderme

### "netlify: command not found"
```bash
npm install -g netlify-cli
```

### Build hatası
```bash
flutter clean
rm -rf build/
flutter pub get
flutter build web --release
```

### Deploy hatası
```bash
# Yeniden login
netlify logout
netlify login

# Yeniden deploy
netlify deploy --prod --dir=build/web
```

## 📚 Detaylı Rehber

Daha fazla bilgi için: [NETLIFY_DEPLOYMENT.md](./NETLIFY_DEPLOYMENT.md)

---

**İyi deploylar! 🚀**

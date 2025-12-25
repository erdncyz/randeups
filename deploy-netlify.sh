#!/bin/bash

# Randeups - Netlify Deployment Script
# Bu script Flutter web uygulamasını build eder ve Netlify'a deploy eder

set -e  # Hata durumunda scripti durdur

echo "🚀 Randeups Netlify Deployment Başlıyor..."
echo ""

# Renk kodları
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# 1. Flutter clean
echo -e "${BLUE}📦 Flutter clean yapılıyor...${NC}"
flutter clean

# 2. Dependencies yükle
echo -e "${BLUE}📥 Dependencies yükleniyor...${NC}"
flutter pub get

# 3. Web build
echo -e "${BLUE}🔨 Web build yapılıyor...${NC}"
flutter build web --release

# 4. Build başarılı kontrolü
if [ -d "build/web" ]; then
    echo -e "${GREEN}✅ Build başarılı!${NC}"
    echo ""
    
    # Build boyutunu göster
    BUILD_SIZE=$(du -sh build/web | cut -f1)
    echo -e "${BLUE}📊 Build boyutu: ${BUILD_SIZE}${NC}"
    echo ""
    
    # Netlify CLI kontrolü
    if command -v netlify &> /dev/null; then
        echo -e "${BLUE}🌐 Netlify'a deploy ediliyor...${NC}"
        netlify deploy --prod --dir=build/web
        echo ""
        echo -e "${GREEN}🎉 Deploy başarılı!${NC}"
    else
        echo -e "${RED}⚠️  Netlify CLI bulunamadı!${NC}"
        echo ""
        echo "Netlify CLI'yi yüklemek için:"
        echo "  npm install -g netlify-cli"
        echo ""
        echo "Veya manuel deploy için:"
        echo "  1. https://app.netlify.com/drop adresine gidin"
        echo "  2. build/web klasörünü sürükleyip bırakın"
        echo ""
    fi
else
    echo -e "${RED}❌ Build başarısız!${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}✨ İşlem tamamlandı!${NC}"

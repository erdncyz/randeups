"""Mağaza görselleri için yerel emülatöre kurgu veriler yazar (canlı veriye dokunmaz).

    firebase emulators:start --only auth,firestore
    python3 scripts/seed_store.py

Buradaki tüm kişi ve işletmeler hayalidir.
"""
import runpy
import urllib.request
import uuid
import json
from datetime import datetime, timedelta, timezone
from pathlib import Path

s = runpy.run_path(str(Path(__file__).with_name("seed_emulator.py")))
account, call, value, STORE = s["account"], s["call"], s["value"], s["STORE"]

account("nar@example.com", "Nar Güzellik", "Cilt bakımı ve manikür.",
        {"category": "beauty", "phone": "05550000004", "address": "Bahariye Cd. 41, Kadıköy"},
        [("Manikür", 45, 450), ("Cilt bakımı", 60, 1100)])
account("mert@example.com", "Mert Aydın", "Fotoğrafçı. Çekim için saat seç.")
account("zeynep@example.com", "Zeynep Arslan", "Yazılımcı.")
account("selin@example.com", "Selin Koç", "İngilizce konuşma pratiği.")
account("ada@example.com", "Ada Yurt", "Koşu ve kahve.")

req = urllib.request.Request(STORE + "/users?pageSize=100",
                             headers={"Authorization": "Bearer owner"})
uid = {d["fields"]["email"]["stringValue"].split("@")[0]: d["fields"]["id"]["stringValue"]
       for d in json.load(urllib.request.urlopen(req))["documents"]}
now = datetime.now(timezone.utc)
today = datetime.now().astimezone().replace(hour=0, minute=0, second=0, microsecond=0)


def put(col, **doc):
    doc["id"] = str(uuid.uuid4())
    call(f"{STORE}/{col}/{doc['id']}",
         {"fields": {k: value(v) for k, v in doc.items()}}, "PATCH")


def appointment(guest, host, title, day, clock, minutes, price, status="accepted", place="Moda Cd. 12, Kadıköy"):
    h, m = map(int, clock.split(":"))
    start = (today + timedelta(days=day, hours=h, minutes=m)).astimezone(timezone.utc)
    put("appointments", senderId=uid[guest], receiverId=uid[host], title=title, description="",
        location=place, dateTime=start, durationMinutes=minutes, status=status,
        createdAt=now, price=price, deletedBy=[])


def message(a, b, text, minutes_ago, read=True):
    put("messages", senderId=uid[a], receiverId=uid[b], content=text, isRead=read,
        timestamp=now - timedelta(minutes=minutes_ago))


# Keşfet sırası takipçi sayısına göredir; kişi ve işletme karışık görünsün.
for rank, who in enumerate(["zeynep", "studyo", "mert", "klinik", "selin", "kuafor"], 1):
    fans = [i for n, i in uid.items() if n not in (who, "elif", "ada", "can")][:rank]
    call(f"{STORE}/users/{uid[who]}?updateMask.fieldPaths=followers",
         {"fields": {"followers": value(fans)}}, "PATCH")

# Pazar kapalı olduğundan "yarın" yerine sıradaki pazartesi kullanılır.
monday = (7 - today.weekday()) % 7 or 7
appointment("mert", "kuafor", "Sakal", 0, "10:00", 30, 300)
appointment("zeynep", "kuafor", "Saç kesimi", 0, "11:30", 45, 600)
appointment("selin", "kuafor", "Saç boyama", 0, "15:00", 120, 1800)
appointment("mert", "kuafor", "Saç kesimi", 0, "17:30", 45, 600)
appointment("elif", "kuafor", "Saç kesimi", monday, "14:30", 45, 600)
appointment("zeynep", "kuafor", "Saç boyama", monday, "10:00", 120, 1800)
appointment("selin", "kuafor", "Sakal", monday, "16:30", 30, 300, "pending")
appointment("mert", "kuafor", "Saç kesimi", monday + 1, "12:00", 45, 600)
appointment("elif", "klinik", "Diş temizliği", monday + 2, "11:00", 60, 1500, place="Bağdat Cd. 210, Maltepe")
appointment("elif", "studyo", "Birebir ders", monday + 3, "18:00", 60, 900, place="Nispetiye Cd. 8, Beşiktaş")

message("elif", "kuafor", "Merhaba, saç kesimi ne kadar sürüyor?", 58)
message("kuafor", "elif", "Yaklaşık 45 dakika. Yıkama dahil.", 55)
message("elif", "kuafor", "Harika, pazartesi 14:30 için istek gönderdim.", 52)
message("kuafor", "elif", "Onayladım, görüşmek üzere.", 50)
message("elif", "kuafor", "Bir de, o gün randevuma arkadaşım da gelebilir mi?", 42)
message("kuafor", "elif", "Tabii, bekleriz. Ona da saç kesimi mi olsun?", 38)
message("elif", "kuafor", "Evet, 15:30 uygunsa harika olur.", 35)
message("kuafor", "elif", "15:30 boş, uygulamadan alabilirsiniz.", 31)
message("elif", "kuafor", "Aldım bile, teşekkürler!", 29)
message("klinik", "elif", "Randevunuzdan önce bir şey yemenizde sakınca yok.", 180)

for who, kind, actor, detail, ago, read in [
        ("elif", "appointmentAccepted", "kuafor", "Saç kesimi", 12, False),
        ("elif", "newMessage", "klinik", "", 180, True),
        ("elif", "appointmentAccepted", "studyo", "Birebir ders", 1500, True),
        ("kuafor", "appointmentRequest", "selin", "Sakal", 6, False)]:
    names = {"kuafor": "Mavi Makas", "klinik": "Işık Diş Kliniği",
             "studyo": "Denge Pilates", "selin": "Selin Koç"}
    put("notifications", userId=uid[who], title="", message="", type=kind,
        timestamp=now - timedelta(minutes=ago), isRead=read, senderId=uid[actor],
        data={"actorName": names[actor], "detail": detail})

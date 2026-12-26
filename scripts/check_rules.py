"""Randevu gizliliğini yerel emülatörde, gerçek oturumlarla dener.

    firebase emulators:start --only auth,firestore
    python3 scripts/check_rules.py

Üç geçici hesap açar: müşteri, işletme ve ikisiyle ilgisi olmayan biri.
"""
import json
import sys
import urllib.error
import urllib.request
import uuid

PROJECT = "randevups-852ad"
AUTH = "http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1"
ROOT = f"projects/{PROJECT}/databases/(default)/documents"
STORE = f"http://127.0.0.1:8085/v1/{ROOT}"
WHEN, LATER = "2030-01-07T10:00:00Z", "2030-01-07T12:00:00Z"
failed = 0


def call(url, body=None, token=None, method="POST"):
    req = urllib.request.Request(
        url, None if body is None else json.dumps(body).encode(), method=method,
        headers={"Content-Type": "application/json",
                 **({"Authorization": f"Bearer {token}"} if token else {})})
    try:
        return 200, json.load(urllib.request.urlopen(req))
    except urllib.error.HTTPError as e:
        return e.code, e.read().decode()


def person():
    _, r = call(f"{AUTH}/accounts:signUp?key=fake", {
        "email": f"{uuid.uuid4().hex}@example.com",
        "password": uuid.uuid4().hex, "returnSecureToken": True})
    return r["localId"], r["idToken"]


def fields(**kw):
    kinds = {str: "stringValue", int: "integerValue"}
    return {k: {"timestampValue": v} if k in ("start", "dateTime")
            else {kinds[type(v)]: str(v)} for k, v in kw.items()}


def put(path, mask=None, **kw):
    w = {"update": {"name": f"{ROOT}/{path}", "fields": fields(**kw)}}
    if mask:
        w["updateMask"] = {"fieldPaths": mask}
    return w


def drop(path):
    return {"delete": f"{ROOT}/{path}"}


def commit(token, *writes):
    return call(f"{STORE}:commit", {"writes": list(writes)}, token)[0]


def get(token, path):
    return call(f"{STORE}/{path}", None, token, "GET")[0]


def query(token, collection, field=None, value=None, parent=""):
    q = {"from": [{"collectionId": collection}]}
    if field:
        q["where"] = {"fieldFilter": {"field": {"fieldPath": field}, "op": "EQUAL",
                                      "value": {"stringValue": value}}}
    code, r = call(f"{STORE}{parent}:runQuery", {"structuredQuery": q}, token)
    return code, [x["document"] for x in r if "document" in x] if code == 200 else []


def expect(name, ok):
    global failed
    failed += not ok
    print(("  tamam  " if ok else "  HATA   ") + name)


(guest, g), (host, h), (_, x) = person(), person(), person()
stranger = _
a, b = uuid.uuid4().hex, uuid.uuid4().hex
appt = dict(senderId=guest, receiverId=host, title="Muayene",
            dateTime=WHEN, durationMinutes=30, status="pending")
busy = f"busy/{host}/times"

print("Randevu almak")
expect("müşteri randevuyu ve dolu saati birlikte yazar", commit(
    g, put(f"appointments/{a}", **appt), put(f"{busy}/{a}", start=WHEN, minutes=30)) == 200)
expect("müşteri kendi randevusunu okur", get(g, f"appointments/{a}") == 200)
expect("işletme kendi randevusunu okur", get(h, f"appointments/{a}") == 200)
expect("müşteri gönderdiklerini listeler", len(query(g, "appointments", "senderId", guest)[1]) == 1)
expect("işletme aldıklarını listeler", len(query(h, "appointments", "receiverId", host)[1]) == 1)

print("İlgisiz kişi")
expect("randevuyu açamaz", get(x, f"appointments/{a}") == 403)
expect("tüm randevuları listeleyemez", query(x, "appointments")[0] == 403)
expect("işletmenin randevularını listeleyemez", query(x, "appointments", "receiverId", host)[0] == 403)
expect("müşterinin randevularını listeleyemez", query(x, "appointments", "senderId", guest)[0] == 403)
expect("randevuyu değiştiremez", commit(
    x, put(f"appointments/{a}", ["status"], status="cancelled")) == 403)
expect("randevuyu silemez", commit(x, drop(f"appointments/{a}")) == 403)
code, docs = query(x, "times", parent=f"/busy/{host}")
expect("dolu saati görür, içinde yalnızca saat ve süre vardır", code == 200
       and [sorted(d["fields"]) for d in docs] == [["minutes", "start"]])
expect("işletmenin saatini kapatamaz", commit(x, put(f"{busy}/{b}", start=LATER, minutes=30)) == 403)
expect("dolu saati boşaltamaz", commit(x, drop(f"{busy}/{a}")) == 403)
expect("oturumsuz kimse dolu saat göremez", get(None, f"{busy}/{a}") == 403)
expect("oturumsuz kimse randevu göremez", get(None, f"appointments/{a}") == 403)

print("Taraflar da sınırı aşamaz")
expect("randevuya üçüncü kişi eklenemez", commit(
    g, put(f"appointments/{a}", ["receiverId"], receiverId=stranger)) == 403)
expect("dolu saate isim yazılamaz", commit(
    h, put(f"{busy}/{b}", start=LATER, minutes=30, title="Muayene")) == 403)
expect("randevu sürerken müşteri saati boşaltamaz", commit(g, drop(f"{busy}/{a}")) == 403)
expect("müşteri randevudan farklı saat kapatamaz", commit(
    g, put(f"appointments/{b}", **appt), put(f"{busy}/{b}", start=LATER, minutes=30)) == 403)

print("İptal")
expect("iptal eden müşteri saati de boşaltır", commit(
    g, put(f"appointments/{a}", ["status"], status="cancelled"), drop(f"{busy}/{a}")) == 200)
expect("saat yeniden boştur", get(x, f"{busy}/{a}") == 404)

print("Tümü geçti." if not failed else f"{failed} kontrol geçmedi.")
sys.exit(bool(failed))

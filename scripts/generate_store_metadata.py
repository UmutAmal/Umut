#!/usr/bin/env python3
from __future__ import annotations

import json
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STORE_ROOT = ROOT / "store"


@dataclass(frozen=True)
class StoreCopy:
    slug: str
    package_id: str
    bundle_id: str
    name: str
    subtitle_en: str
    subtitle_tr: str
    short_en: str
    short_tr: str
    full_en: str
    full_tr: str
    keywords: list[str]
    age_note_en: str
    age_note_tr: str


GAMES = [
    StoreCopy(
        slug="meme-dash-arena",
        package_id="com.umuty.memedasharena",
        bundle_id="com.umuty.memedasharena",
        name="Meme Dash Arena",
        subtitle_en="Meme runner chaos",
        subtitle_tr="Kaotik meme koşusu",
        short_en="Run, dodge, slide, and survive weird challenge mutators.",
        short_tr="Koş, kaç, kay ve tuhaf meydan okumalarda hayatta kal.",
        full_en=(
            "Meme Dash Arena is an offline arcade runner built around quick stages, strange mutators, "
            "collectible cosmetics, and replayable challenge routes. Each stage mixes lane movement, jumps, "
            "slides, coins, hazards, and rule twists so short sessions still feel different. No real meme faces, "
            "brands, songs, accounts, ads, or online tracking are used."
        ),
        full_tr=(
            "Meme Dash Arena; kısa bölümler, tuhaf mutator kuralları, kozmetik açılımlar ve tekrar oynanabilir "
            "challenge rotaları üzerine kurulu çevrimdışı bir arcade runner oyunudur. Her bölüm şerit değiştirme, "
            "zıplama, kayma, coin, engel ve kural değişimlerini karıştırır. Gerçek meme yüzü, marka, şarkı, hesap, "
            "reklam veya çevrimiçi takip kullanılmaz."
        ),
        keywords=["runner", "arcade", "meme", "challenge", "offline", "skins"],
        age_note_en="Mild cartoon obstacles and fail humor. No realistic violence, gambling, chat, or user-generated content.",
        age_note_tr="Hafif çizgi engeller ve düşme mizahı. Gerçekçi şiddet, kumar, sohbet veya kullanıcı içeriği yok.",
    ),
    StoreCopy(
        slug="merge-shitpost-market",
        package_id="com.umuty.mergememarket",
        bundle_id="com.umuty.mergememarket",
        name="Merge Meme Market",
        subtitle_en="Absurd merge shop",
        subtitle_tr="Absürt birleştirme dükkanı",
        short_en="Merge silly items, finish orders, and grow an absurd offline shop.",
        short_tr="Saçma eşyaları birleştir, siparişleri bitir, dükkanı büyüt.",
        full_en=(
            "Merge Meme Market is an offline merge puzzle game about building a playful market of original, "
            "absurd items. Combine pieces on the board, complete orders, unlock item chains, and push through "
            "hundreds of compact missions. The game uses original item art and does not include real brands, "
            "real meme faces, social media screenshots, ads, accounts, or online tracking."
        ),
        full_tr=(
            "Merge Meme Market; orijinal ve absürt eşyalarla dolu eğlenceli bir pazar kurduğun çevrimdışı bir "
            "merge puzzle oyunudur. Tahtadaki parçaları birleştir, siparişleri tamamla, eşya zincirlerini aç ve "
            "yüzlerce kısa görevi geç. Gerçek marka, gerçek meme yüzü, sosyal medya ekran görüntüsü, reklam, "
            "hesap veya çevrimiçi takip içermez."
        ),
        keywords=["merge", "puzzle", "market", "offline", "collection", "items"],
        age_note_en="Comedic item names and harmless absurdity. No gambling, chat, realistic violence, or user-generated content.",
        age_note_tr="Komik eşya adları ve zararsız absürtlük. Kumar, sohbet, gerçekçi şiddet veya kullanıcı içeriği yok.",
    ),
    StoreCopy(
        slug="parkur-fail-simulator",
        package_id="com.umuty.parkourfailsimulator",
        bundle_id="com.umuty.parkourfailsimulator",
        name="Parkour Fail Simulator",
        subtitle_en="Funny parkour fails",
        subtitle_tr="Komik parkur düşüşleri",
        short_en="Jump, retry, and master compact parkour stages full of funny fails.",
        short_tr="Zıpla, tekrar dene ve komik düşüşlü parkurlarda ustalaş.",
        full_en=(
            "Parkour Fail Simulator is an offline 2.5D parkour game focused on fast retries, compact stages, "
            "medal goals, and controlled comedy fails. Stages mix platforms, bounce pads, fake finishes, timed "
            "drops, gaps, and quick recovery loops. The game uses original characters and props, with no real "
            "people, brands, songs, accounts, ads, or online tracking."
        ),
        full_tr=(
            "Parkour Fail Simulator; hızlı tekrar deneme, kısa bölümler, madalya hedefleri ve kontrollü komik "
            "düşüşler üzerine kurulu çevrimdışı bir 2.5D parkur oyunudur. Bölümler platform, zıplatıcı, sahte bitiş, "
            "zamanlı düşen zemin, boşluk ve hızlı toparlanma döngülerini karıştırır. Gerçek kişi, marka, şarkı, "
            "hesap, reklam veya çevrimiçi takip içermez."
        ),
        keywords=["parkour", "platformer", "fail", "offline", "retry", "arcade"],
        age_note_en="Comedic falls and slapstick impacts. No blood, realistic injury, chat, gambling, or user-generated content.",
        age_note_tr="Komik düşüşler ve slapstick çarpışmalar. Kan, gerçekçi yaralanma, sohbet, kumar veya kullanıcı içeriği yok.",
    ),
    StoreCopy(
        slug="chaos-street-arena",
        package_id="com.umuty.chaosstreetarena",
        bundle_id="com.umuty.chaosstreetarena",
        name="Chaos Street Arena",
        subtitle_en="Sandbox street chaos",
        subtitle_tr="Sandbox sokak kaosu",
        short_en="Spawn props, bonk NPCs, break objects, and clear chaotic arenas.",
        short_tr="Eşya çıkar, NPC’leri patakla, objeleri kır ve arenaları temizle.",
        full_en=(
            "Chaos Street Arena is an offline sandbox brawler about playful slapstick chaos. Spawn props, throw "
            "objects, break scenery, trigger funny NPC reactions, and clear compact arena missions. The game uses "
            "original stylized characters, props, sounds, and UI. It does not include real brands, real people, "
            "copyrighted meme characters, songs, accounts, ads, chat, or online tracking."
        ),
        full_tr=(
            "Chaos Street Arena; eğlenceli slapstick kaos üzerine kurulu çevrimdışı bir sandbox dövüş oyunudur. "
            "Eşyalar çıkar, objeleri fırlat, dekorları kır, komik NPC tepkileri tetikle ve kısa arena görevlerini "
            "temizle. Orijinal stilize karakterler, objeler, sesler ve arayüz kullanır. Gerçek marka, gerçek kişi, "
            "telifli meme karakteri, şarkı, hesap, reklam, sohbet veya çevrimiçi takip içermez."
        ),
        keywords=["sandbox", "brawler", "chaos", "offline", "props", "arcade"],
        age_note_en="Frequent cartoon slapstick and object-breaking against stylized NPCs. No blood, gore, realistic injury, chat, or gambling.",
        age_note_tr="Stilize NPC’lere karşı sık çizgi/slapstick şiddet ve eşya kırma. Kan, vahşet, gerçekçi yaralanma, sohbet veya kumar yok.",
    ),
]


def write_json(path: Path, payload: dict) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(payload, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")


def write_privacy_policies() -> None:
    STORE_ROOT.mkdir(parents=True, exist_ok=True)
    (STORE_ROOT / "privacy-policy.en.md").write_text(
        """# Umuty Games Privacy Policy

Last updated: 2026-05-20

Umuty games are designed as offline-first mobile games.

Current v1 builds do not collect, share, sell, or transmit personal data. They do not include accounts, analytics SDKs, advertising SDKs, cloud save, chat, location access, camera access, microphone access, photo library access, contacts access, or third-party login.

The games may save gameplay progress, settings, unlocks, and local preferences on the player's device. This local save data stays on the device unless the player or operating system backs it up through platform-level tools outside the game.

If future versions add ads, analytics, cloud features, purchases, leaderboards, or online services, this policy and each store privacy declaration must be updated before release.

Contact and public policy URL are release blockers until the final developer account, company/sole proprietorship details, and support website are ready.
""",
        encoding="utf-8",
    )
    (STORE_ROOT / "privacy-policy.tr.md").write_text(
        """# Umuty Oyunları Gizlilik Politikası

Son güncelleme: 2026-05-20

Umuty oyunları çevrimdışı öncelikli mobil oyunlar olarak tasarlanır.

Mevcut v1 sürümleri kişisel veri toplamaz, paylaşmaz, satmaz veya iletmez. Hesap, analiz SDK'sı, reklam SDK'sı, bulut kayıt, sohbet, konum erişimi, kamera erişimi, mikrofon erişimi, fotoğraf arşivi erişimi, rehber erişimi veya üçüncü taraf giriş sistemi içermez.

Oyunlar ilerleme durumunu, ayarları, açılan içerikleri ve yerel tercihleri oyuncunun cihazında saklayabilir. Bu yerel kayıt verisi, oyuncu veya işletim sistemi platform seviyesindeki yedekleme araçlarını kullanmadığı sürece cihazda kalır.

Gelecek sürümlerde reklam, analiz, bulut özellikleri, satın alma, liderlik tablosu veya çevrimiçi servis eklenirse bu politika ve her mağaza gizlilik beyanı yayın öncesinde güncellenmelidir.

Final geliştirici hesabı, şirket/şahıs işletmesi bilgileri ve destek sitesi hazır olana kadar iletişim bilgisi ve herkese açık gizlilik politikası URL'si yayın engelidir.
""",
        encoding="utf-8",
    )


def listing_payload(game: StoreCopy, locale: str) -> dict:
    is_tr = locale == "tr"
    return {
        "schema_version": 1,
        "locale": locale,
        "game_slug": game.slug,
        "package_id": game.package_id,
        "bundle_id": game.bundle_id,
        "app_name": game.name,
        "subtitle": game.subtitle_tr if is_tr else game.subtitle_en,
        "short_description": game.short_tr if is_tr else game.short_en,
        "full_description": game.full_tr if is_tr else game.full_en,
        "ios_keywords": game.keywords,
        "promotional_text": game.short_tr if is_tr else game.short_en,
        "support_url": "TODO_PUBLIC_SUPPORT_URL",
        "marketing_url": "TODO_PUBLIC_MARKETING_URL",
        "privacy_policy_url": "TODO_PUBLIC_PRIVACY_POLICY_URL",
        "privacy_policy_repo_path": f"store/privacy-policy.{locale}.md",
        "copyright": "© 2026 Umuty",
        "release_notes_v1": "İlk sürüm." if is_tr else "Initial release.",
    }


def privacy_payload(game: StoreCopy) -> dict:
    return {
        "schema_version": 1,
        "game_slug": game.slug,
        "package_id": game.package_id,
        "bundle_id": game.bundle_id,
        "offline_first": True,
        "contains_ads": False,
        "contains_iap": False,
        "requires_account": False,
        "user_data_collected": False,
        "user_data_shared": False,
        "tracking": False,
        "permissions_expected": [],
        "local_data_only": ["save_progress", "settings", "unlocks"],
        "apple_app_privacy": {
            "data_not_collected": True,
            "tracking": False,
            "third_party_partner_data": False,
        },
        "google_play_data_safety": {
            "collects_user_data": False,
            "shares_user_data": False,
            "data_encrypted_in_transit": "not_applicable_offline_no_collection",
            "user_can_request_deletion": "not_applicable_no_account_no_collection",
            "privacy_policy_required": True,
        },
        "release_blockers": [
            "Replace TODO_PUBLIC_PRIVACY_POLICY_URL with the final public privacy policy URL.",
            "Replace TODO_PUBLIC_SUPPORT_URL with the final public support/contact page.",
            "Recheck this declaration if ads, analytics, cloud save, purchases, leaderboards, crash reporting, or online services are added.",
        ],
    }


def age_payload(game: StoreCopy) -> dict:
    return {
        "schema_version": 1,
        "game_slug": game.slug,
        "apple_age_rating_questionnaire_note_en": game.age_note_en,
        "apple_age_rating_questionnaire_note_tr": game.age_note_tr,
        "google_play_content_rating_note_en": game.age_note_en,
        "google_play_content_rating_note_tr": game.age_note_tr,
        "known_content_flags": {
            "realistic_violence": False,
            "blood_or_gore": False,
            "gambling": False,
            "loot_boxes": False,
            "chat": False,
            "user_generated_content": False,
            "ads": False,
            "location": False,
        },
        "manual_review_required": True,
        "release_blockers": [
            "Complete Apple age rating questionnaire in App Store Connect.",
            "Complete Google Play/IARC content rating questionnaire in Play Console.",
            "Chaos Street Arena should be reviewed carefully for cartoon/slapstick violence frequency.",
        ],
    }


def write_store_readme() -> None:
    STORE_ROOT.mkdir(parents=True, exist_ok=True)
    (STORE_ROOT / "README.md").write_text(
        """# Umuty Store Readiness

This folder holds store-facing copy, privacy declarations, age-rating notes, and release blockers for all four Umuty games.

Official references checked on 2026-05-20:
- Apple App Privacy Details: https://developer.apple.com/app-store/app-privacy-details/
- Apple App Store Connect age ratings: https://developer.apple.com/help/app-store-connect/reference/age-ratings/
- Google Play Data safety: https://support.google.com/googleplay/android-developer/answer/10787469
- Google Play target audience and app content: https://support.google.com/googleplay/android-developer/answer/9867159
- Google Play content ratings: https://support.google.com/googleplay/android-developer/answer/9859655

Current v1 assumption:
- offline-first
- no ads
- no analytics
- no accounts
- no online tracking
- no third-party login
- no real brands, real meme faces, songs, social screenshots, fan art, or celebrity likenesses
- local save/settings/unlocks only

Strict release blockers:
- public privacy policy URL
- public support/contact URL
- Apple Team ID/signing assets
- final App Store Connect age-rating questionnaire
- final Google Play Data safety form
- final Google Play target audience/content declaration
- final Google Play/IARC content rating questionnaire
- store screenshots captured from representative polished scenes

Screenshot asset notes:
- Store screenshot candidates are generated by `scripts/generate_store_screenshots.py`.
- They use original in-repo Umuty game atlas art and layouts.
- Text rendering uses Noto Sans from the Noto Fonts project under the SIL Open Font License; see `store/fonts/OFL.txt`.
- Current generated targets are Apple iPhone 6.9 inch `1290x2796`, Apple iPad 13 inch `2064x2752`, and Google Play phone `1080x1920`.
- These generated screenshots are release candidates, but strict final review should compare them against live gameplay captures before upload.
""",
        encoding="utf-8",
    )


def main() -> int:
    write_store_readme()
    write_privacy_policies()
    for game in GAMES:
        game_root = STORE_ROOT / game.slug
        write_json(game_root / "listing.en.json", listing_payload(game, "en"))
        write_json(game_root / "listing.tr.json", listing_payload(game, "tr"))
        write_json(game_root / "privacy.json", privacy_payload(game))
        write_json(game_root / "age_rating_notes.json", age_payload(game))
    print(f"Generated store metadata for {len(GAMES)} games under {STORE_ROOT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

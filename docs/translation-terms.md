# Terms that must match the game

The words Riding Trainer shares with the game, in the game's seven languages. Taken from the game's own
interface text (ESO 12.1.7, `C:/src/esoui/esoui/lang/*_client.lua`), except where a source is given.

Codes used by the game: `en`, `de`, `fr`, `es`, `ru`, `jp` (not `ja`), `zh`.

## 1. Read from the game while playing: never translate

The addon asks the game for these with `GetString`, so they always match.

| Term | English | German | French | Spanish | Russian | Japanese | Chinese |
|---|---|---|---|---|---|---|---|
| Speed<br>`SI_RIDINGTRAINTYPE1` | Speed | Geschwindigkeit | Vitesse | Velocidad | Скорость | スピード | 速度 |
| Carry Capacity<br>`SI_RIDINGTRAINTYPE2` | Carry Capacity | Tragekapazität | Capacité de port | Capacidad de carga | Грузоподъемность | 運搬能力 | 载重 |
| Stamina<br>`SI_RIDINGTRAINTYPE3` | Stamina | Ausdauer | Vigueur | Aguante | Запас сил | スタミナ | 耐力 |

Done everywhere, including the skill order settings. The buttons of the gamepad settings (Select, Back) also come from the game.

## 2. Copy exactly

| Term | English | German | French | Spanish | Russian | Japanese | Chinese |
|---|---|---|---|---|---|---|---|
| Riding skill<br>`SI_STATS_RIDING_SKILL` | Riding Skill | Reitfähigkeit | Compétence de monture | Habilidad de montar | Навык верховой езды | 騎乗スキル | 骑术技能 |
| Gold<br>`SI_GAMEPAD_INVENTORY_AVAILABLE_FUNDS` | Gold | Gold | Or | Oro | Золото | ゴールド | 金币 |
| An amount of gold<br>`SI_MONEY_FORMAT` | <<1>> gold | <<F:1>> Gold | <<F:1[1 pièce/$d pièces]>> d'or | <<1>> de oro | <<F:1>> зол. | <<1>>ゴールド | <<1>>金币 |
| Bank<br>`SI_CURRENCYLOCATION1` | Bank | Bank | Banque | Banco | Банк | 銀行 | 银行 |
| Character<br>`SI_CURRENCYLOCATION0` | Character | Charakter | Personnage | Personaje | Персонаж | キャラクター | 角色 |
| Compass<br>`SI_HUD_EDITOR_COMPASS` | Compass | Kompass | Boussole | Brújula | Компас | コンパス | 罗盘 |
| Settings<br>`SI_GAME_MENU_SETTINGS` | Settings | Einstellungen | Réglages | Ajustes | Настройки | 設定 | 设置 |
| Ready<br>`SI_GAMEPAD_STABLE_TRAINABLE_READY` | Ready | Bereit | Prêt | Preparado | Готово | 準備完了 | 准备完毕 |
| Log in<br>`SI_PRESS_START_PROFILE` | Log In | Anmelden | Se connecter | Iniciar sesión | Войти в игру | ログイン | 登录 |
| Withdraw gold<br>`SI_GAMEPAD_BANK_WITHDRAW_GOLD_ENTRY_NAME` | Withdraw Gold | Gold entnehmen | Retirer de l'or | Retirar oro | Снять золото | ゴールド引き出し | 取出金币 |

Inside sentences they take the grammar of the sentence ("d'or", "золота").

Stablemaster, as written under the character's name in the world. Not in the interface text: taken from the addon
Collectibles Tracker 3.6.8, which lists it under what looks like the game's own text id (`76200101-0-19`).
All six translations confirmed by the user in the game, 2026-12-28.

| Term | English | German | French | Spanish | Russian | Japanese | Chinese |
|---|---|---|---|---|---|---|---|
| Stablemaster | Stablemaster | Stallmeister | Maître des écuries | Jefe de establo | Хозяин конюшни | 馬屋の親方 | 马厩主 |

## 3. Use the game's wording, inside our own sentences

| Term | English | German | French | Spanish | Russian | Japanese | Chinese |
|---|---|---|---|---|---|---|---|
| to train (a riding skill)<br>`SI_STATS_RIDING_TRAINABLE_TOOLTIP` | train | ausbilden | entraîner | entrenar | совершенствовать | レッスンを受け | 训练 |
| Train (button)<br>`SI_GAMEPAD_STABLE_TRAIN` | Train | Erlernen | Entraînement | Entrenar | Повышение навыка верховой езды | 訓練 | 训练 |
| to raise, upgrade a skill<br>`SI_STABLE_NOT_TRAINABLE_TOOLTIP` | upgraded | verbessert | amélioré | mejorado | усовершенствовали | 上がった | 升级 |
| from X to Y<br>`SI_RIDING_SKILL_ANNOUCEMENT_SKILL_INCREASE` | from <<2>> to <<3>> | von <<2>> auf <<3>> | de <<X:2>> à <<X:3>> | de <<X:2>> a <<X:3>> | с <<2>> до <<3>> | <<2>>から<<3>>に | 从<<2>>提高到了<<3>> |
| fully trained<br>`SI_GAMEPAD_STABLE_FULLY_UPGRADED_WARNING` | fully upgraded | vollständig | niveau maximum | mejorado completamente | полностью улучшили | 最大限にアップグレード済み | 已到上限 |
| in combat<br>`SI_MOUNTFAILUREREASON5` | in combat | im Kampf | en combat | en combate | в бою | 戦闘中 | 战斗时 |
| log in with a character<br>`SI_MARKET_PRODUCT_TOOLTIP_PURCHASABLE_ON_ALT_CHARACTER_DESCRIPTION` | log in with a character | Loggt Euch mit einem Charakter ein | Connectez-vous à un personnage | inicia sesión con un personaje | войдите в игру за персонажа | キャラクターでログイン | 登录一个 |
| another character<br>`SI_ARMORY_BUILD_EQUIPMENT_MISSING_TOOLTIP` | another character | einem anderen Charakter | un autre personnage | otro personaje | другого персонажа | 他のキャラクター | 另一个角色 |

## 4. Lesson

The addon says "lesson" everywhere, but the game's English interface never does.

- German: "Reitstunde": the game's training tab is "Reitstunden" (`SI_STABLE_STABLES_TAB`).
- Japanese: "レッスン", from the tooltips about training. We write "騎乗レッスン", like "騎乗スキル". A crown lesson
  says the same (the user's screenshot, 2026-12-28): "クラウンレッスン: 騎乗ウエイト".
- French: "leçon" (the user, 2026-12-28). We write "leçon d'équitation": the game's training tab is "Entraîneur
  d'équitation" (`SI_STABLE_STABLES_TAB`). The skills stay "compétences de monture".
- Spanish: "lección" (the user, 2026-12-28). We write "lección de montar", like "habilidad de montar" and the game's
  training tab, "Entrenamiento de montar".
- Russian: "урок верховой езды", read on a crown lesson (the user's screenshot, 2026-12-28): "Кронный урок верховой езды —
  Грузоподъемность".
- Chinese: "课程", read on a crown lesson (the user's screenshot, 2026-12-28): "王冠课程：骑乘容量". We write "骑术课程", like
  "骑术技能" and "骑术训练" (`SI_STAT_GAMEPAD_RIDING_HEADER_TRAINING`).

## 5. Where the game does not agree with itself

- French riding skill: "compétence de monture" (stable and character windows) and "compétence d'équitation" (messages).
  Use the first.
- Stablemaster in the tooltips: "maestro de establo" (Spanish), "親方" (Japanese), "马厩管理员" (Chinese). Use the title in
  section 2, which players see on the character.
- Gamepad character sheet: other names for the skills ("Tragkraft des Reittiers", "騎乗ウエイト"). Use section 1.
- Ready: our Russian sentences say "доступен" (available), because "готово" does not fit a lesson.

## 6. Forms to follow

- Address the player as the game does: "Ihr/Euch" with capitals (German), "vous" (French), "tú" (Spanish), "вы" (Russian), "你" (Chinese).
- Thousands: 30,000 in English, Japanese and Chinese; 30.000 in German; 30 000 with a no-break space in French,
  Spanish and Russian (`SI_DIGIT_GROUP_SEPARATOR`).
- Gold: the "g" of "500g" is English only (`gold` in `Localization/`). See "An amount of gold" in section 2. `<<F:1>>` puts the
  thousands separator of the language.
- Russian: "еще", never "ещё"; "зол." brings its own full stop, so the sentence does not add one after it.
- Japanese: half-width ": ", "( )" and ", ", no word for "and" in lists. Chinese: full-width punctuation, "、" in lists.
- Plurals: use the game's `<<1[one/many]>>` (three forms in Russian), not an added "s".

## 7. Not translated

"Riding Trainer", the addon's name (also the English name of the game's training tab), `/ridetrain`, character names, and the lines for the log only.

## 8. Ours to translate freely

Banner, alert, preview, "Carry" as a setting's verb, "Do not carry gold", "Every lesson left", "trained today",
"left to right", "top to bottom".

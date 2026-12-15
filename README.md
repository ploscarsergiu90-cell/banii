# Banii sau Viața: aplicație de evidență financiară (PWA pentru iPhone)

## Fișiere
| Fișier | Rol |
|---|---|
| `index.html` | Toată aplicația: design (CSS), logică și grafice. **Aici faci modificările.** |
| `sw.js` | Service worker: aplicația pornește și offline. |
| `manifest.webmanifest`, `icons/` | Nume, iconiță și afișare full screen pe iPhone. |
| `supabase/schema.sql` | Tabela pentru sincronizare. Se rulează o singură dată în Supabase. |

## 1. Publicarea pe GitHub Pages (gratuit, ~10 min)
1. Fă-ți cont pe github.com.
2. **New repository**, cu numele de exemplu `banii`. Alege **Public**: GitHub Pages e gratuit doar pentru depozite publice. Datele tale nu ajung în depozit, ele stau în Supabase și pe telefon.
3. **Add file → Upload files**. Trage în pagină tot conținutul folderului `banii-sau-viata` (cu folderele `icons` și `supabase`), apoi apasă **Commit changes**.
4. **Settings → Pages**. La **Source** alegi *Deploy from a branch*, apoi *Branch: main*, folderul */ (root)*, și apeși **Save**.
5. După 1–2 minute aplicația e disponibilă la `https://<utilizator>.github.io/banii/`.

## 2. Configurarea Supabase pentru sincronizare (gratuit, ~10 min)
1. Fă-ți cont pe supabase.com și apasă **New project**. Ca regiune alege Frankfurt (eu-central-1).
2. Mergi la **SQL Editor → New query**, lipește conținutul din `supabase/schema.sql` și apasă **Run**.
3. Mergi la **Authentication → Sign In / Providers → Email** și dezactivează **Confirm email**. Fiind singurul utilizator, nu ai nevoie de confirmare.
4. Copiază din **Project Settings** două valori: **Project URL** și **Publishable key** (sau *anon key*, la proiectele mai vechi).
5. Pe telefon deschizi aplicația, apeși ⚙️ (Setări), lipești URL-ul și cheia, apoi **Salvează conexiunea**. Urmează **Cont nou** cu emailul și o parolă.
6. **Important:** după ce ți-ai creat contul, mergi în Supabase la **Authentication → Sign In / Providers** și dezactivează **Allow new users to sign up**. Așa nimeni altcineva nu-și mai poate face cont pe proiectul tău.

Dacă numele meniurilor din Supabase diferă puțin, e din cauza actualizărilor interfeței. Funcțiile sunt aceleași.

## 3. Instalarea pe iPhone
1. Deschizi linkul GitHub Pages în **Safari**. Nu merge din Chrome pe iOS.
2. Apeși butonul **Share** (pătratul cu săgeata), apoi **Add to Home Screen** (Adaugă pe ecranul principal).
3. Deschizi aplicația de pe Home Screen și te autentifici **în aplicație**. Safari și aplicația instalată au stocări separate.

## Securitate și date
- Cheia publishable/anon poate fi publică. Datele sunt protejate de Row Level Security: fiecare cont își vede doar rândurile proprii.
- Conexiunea (URL și cheie) se salvează doar pe telefon, nu în fișiere.
- Aplicația merge și fără internet. Modificările se trimit în cloud când revine conexiunea.
- Supabase pune pe pauză proiectele gratuite după o perioadă fără activitate (de obicei 7 zile; verifică pe pagina lor de prețuri). Dacă folosești aplicația zilnic, nu se întâmplă. Dacă se întâmplă, apeși **Restore** în panoul Supabase. Datele nu se pierd, iar pe telefon rămâne o copie locală.
- Fă din când în când **Setări → Export JSON** (salvezi fișierul în iCloud Drive) ca backup suplimentar.

## Cum modifici aplicația
1. Editezi `index.html`. Pentru lucrurile uzuale ai nevoie doar de blocul `CONFIG` de la începutul scriptului:
   - `categories`: categoriile implicite (id, nume, icon, tip, buget). Ele se creează o singură dată. După aceea le editezi direct din aplicație (tab-ul Bugete).
   - `fxDefault`, `swrDefault`, `emergencyMonths`: cursul, rata pentru crossover și numărul de luni pentru fondul de urgență.
   - Culorile temei sunt în `:root` din `<style>` (lumină) și în blocul `prefers-color-scheme: dark` (întuneric).
2. În `sw.js` crești `VERSION` (de exemplu `bsv-v1.0.1`).
3. Urci fișierele modificate pe GitHub (**Add file → Upload files**, cu suprascriere).
4. Pe iPhone închizi și redeschizi aplicația. Uneori e nevoie de două redeschideri.

## Ce face fiecare ecran
| Ecran | Conținut | Pasul din carte |
|---|---|---|
| Acasă | Economii și rata de economisire, ore de viață, graficul de perete (venituri / cheltuieli / venit din investiții), cheltuieli pe categorii, rata de economisire pe 12 luni | 3, 5 |
| Tranzacții | Lista lunii, adăugare în lei sau euro cu cursul salvat, tranzacții recurente | 2, 3 |
| Bugete | Buget pe categorie, ore de viață, evaluarea cu cele 3 întrebări (+ / 0 / −) | 3, 4, 6 |
| Avere | Active și datorii cu sold lunar, evoluția averii nete, câștigurile din toată viața | 1, 8, 9 |
| Cei 9 pași | Ghid cu bifă, calculatorul de salariu real pe oră, crossover, fond de urgență | 1–9 |

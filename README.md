# Banii sau Viața: aplicație de evidență financiară (PWA pentru iPhone)

Aplicație pentru familie și prieteni: fiecare are contul lui și își vede doar datele proprii. Conturile se creează doar pe bază de invitație.

## Fișiere
| Fișier | Rol |
|---|---|
| `index.html` | Toată aplicația: design, logică, grafice. **Aici faci modificările.** |
| `sw.js` | Service worker: aplicația pornește și offline. |
| `manifest.webmanifest`, `icons/` | Nume, iconiță și afișare full screen pe iPhone. |
| `supabase/schema.sql` | Tabela și regulile de securitate (deja aplicate pe proiectul `Banii_sau_viata`). |
| `../banii-backup/` | Backup automat criptat + keep-alive. Merge într-un depozit GitHub **privat** separat. |

---

## Pentru utilizatori (ce le trimiți)
1. Deschide în **Safari** linkul `https://<utilizator>.github.io/banii/`.
2. Apasă **Share → Add to Home Screen → Add**.
3. Deschide aplicația de pe ecranul principal și autentifică-te cu emailul și parola temporară primite.
4. Aplicația îți cere să alegi o parolă personală.
5. În **Cei 9 pași → Pasul 2** completezi salariul și orele. De acolo pornește calculul orelor de viață.

---

## Pentru administrator

### Adaugi un utilizator nou
1. În Supabase mergi la **Authentication → Users → Add user → Create new user**.
2. Completezi emailul persoanei și o **parolă temporară**. Bifezi **Auto Confirm User** și apeși **Create user**.
3. Îi trimiți persoanei linkul aplicației, emailul și parola temporară.
4. La prima autentificare, aplicația o obligă să-și aleagă o parolă proprie. Tu nu o vei ști.

### Cineva și-a uitat parola
- **Varianta simplă (merge oricând):** în **Authentication → Users** ștergi utilizatorul și îl creezi din nou cu o parolă temporară. **Atenție: așa se șterg și datele lui de pe server.** Datele de pe telefonul lui se urcă din nou automat doar dacă se autentifică pe același dispozitiv. Folosește varianta asta doar pentru conturi noi, fără date.
- **Varianta corectă, care păstrează datele:** rulezi în **SQL Editor**:
  ```sql
  update auth.users
  set encrypted_password = extensions.crypt('ParolaTemporara123', extensions.gen_salt('bf')),
      raw_user_meta_data = coalesce(raw_user_meta_data,'{}') - 'pw_set'
  where email = 'persoana@exemplu.ro';
  ```
  Îi trimiți parola temporară. La autentificare, aplicația îi cere să-și aleagă una nouă.
- **Varianta automată, cu buton „Am uitat parola” și cod pe email:** necesită SMTP propriu (vezi mai jos). Fără SMTP, Supabase trimite emailuri doar membrilor echipei proiectului, cu o limită mică pe oră.

### Opțional: email propriu (SMTP), pentru „Am uitat parola”
1. Îți faci cont la un serviciu de email tranzacțional, de exemplu Brevo sau Resend. Au planuri gratuite pentru volum mic, dar condițiile se pot schimba, așa că verifică-le.
2. În Supabase, la **Authentication → Emails → SMTP Settings**, completezi datele SMTP primite de la serviciu.
3. La **Authentication → Emails → Templates → Magic Link**, înlocuiești conținutul cu:
   ```html
   <h2>Codul tău pentru Banii sau Viața</h2>
   <p>Introdu acest cod în aplicație: <b style="font-size:22px">{{ .Token }}</b></p>
   <p>Dacă nu tu ai cerut codul, ignoră acest email.</p>
   ```
   Fără `{{ .Token }}` în șablon, emailul conține doar un link, care se deschide în Safari, nu în aplicație.

### Setări Supabase care trebuie să rămână așa
| Setare | Valoare | De ce |
|---|---|---|
| Authentication → Sign In / Providers → **Allow new users to sign up** | **Oprit** | Conturi doar pe invitație. |
| Authentication → Sign In / Providers → Email → **Confirm email** | Oprit | Conturile le creezi tu și le confirmi la creare. |
| Tabela `records`: **RLS** | Activ | Fiecare utilizator își vede doar datele proprii. |

### Cum se separă datele
- Pe server, fiecare rând are `user_id`. Regulile RLS permit fiecărui cont să citească și să scrie doar rândurile proprii. Accesul fără cont e blocat complet.
- Pe telefon, datele locale aparțin unui singur cont. La deconectare se șterg de pe dispozitiv, după ce se trimit pe server. Dacă pe același dispozitiv intră altcineva, nu vede nimic din datele celui dinainte.
- Fiecare utilizator își poate șterge singur contul și toate datele, din **Setări → Șterge contul și toate datele**.

### Backup și pauza Supabase
- Proiectul gratuit e pus pe pauză (nu șters) dacă nu are activitate o săptămână. Îl reactivezi cu un clic timp de 90 de zile; după aceea poți descărca backupul.
- Workflow-ul din `banii-backup` face zilnic o interogare (ca proiectul să nu intre pe pauză) și duminica un backup criptat. Instrucțiunile sunt în `banii-backup/README.md`.
- Planul gratuit **nu are backup zilnic pe server**. Dacă mai mulți oameni depind de aplicație, planul Pro (~25 $/lună) adaugă backup zilnic pe 7 zile și elimină pauza.

---

## Cum modifici aplicația
1. Editezi `index.html`. Setările uzuale sunt în blocul `CONFIG` de la începutul scriptului: serverul Supabase, categoriile implicite pentru utilizatorii noi, cursul, rata pentru crossover, lunile pentru fondul de urgență.
2. În `sw.js` crești `VERSION` (de exemplu `bsv-v1.1.1`), iar în `index.html` crești `APP_VERSION`.
3. Urci fișierele modificate pe GitHub (**Add file → Upload files**, cu suprascriere).
4. Utilizatorii închid și redeschid aplicația. Uneori e nevoie de două redeschideri.

## Ce face fiecare ecran
| Ecran | Conținut | Pasul din carte |
|---|---|---|
| Acasă | Economii, rata de economisire, ore de viață, graficul de perete, cheltuieli pe categorii, rata de economisire pe 12 luni | 3, 5 |
| Tranzacții | Lista lunii, lei sau euro cu cursul salvat, tranzacții recurente | 2, 3 |
| Bugete | Buget pe categorie, ore de viață, evaluarea cu cele 3 întrebări | 3, 4, 6 |
| Avere | Active și datorii cu sold lunar, evoluția averii nete, câștigurile din toată viața | 1 |
| Cei 9 pași | Ghid cu bifă, salariul real pe oră, crossover, fond de urgență | 1–9 |

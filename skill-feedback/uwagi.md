# Uwagi do skilli

## 2026-12-08 · /product (mapa etapów) · repo produktu użytkownika (tryb szuflady)

1. **Pasek postępu i stany „done” nie pasują do produktu rozwijanego bez końca.** Status: `applied`
   (0.14.1).
   - Co się stało: `/product` pokazał pasek `done 0 of 14 · 2 partial · 12 missing`; produkt rozwijany po trochu nigdy
     się nie kończy, więc „ile z 14 done” niewiele mówi. Wersja skrócona (bez pełnej mapy) odrzucona: „pokazuje
     jeszcze mniej niż było”.
   - Przyjęte: tabela `# · etap · ostatni ruch (↑ + data DD.MM.RRRR) · co się ruszyło · czego brakuje · plik`, bez
     paska, nieruszone etapy zwinięte („czeka”); ↑ = zmiana rekordu od poprzedniego snapshotu w journey.md.
     Przed zestawieniem „co działa, co w planie” sprawdzić git log i kod, nie tylko brief/AGENTS.md (AI pominęło
     dokument i podało zrobione A-12 jako plan).
   - Poprawione: `product/SKILL.md` (Method 1 i 4, wiersz etapu 7, reguła 12, output_format), `scripts/progress.py`,
     `scripts/smoke.sh` (GATE 2), RETIRED `journey bar`.

2. **Brak ścieżki „spisz stan wstecz” dla produktu zbudowanego przed rekordami.** Status: `applied`
   (0.14.1, `advisor-contract:v4`).
   - Co się stało: produkt (edytor + PDF) powstał przed `docs/product/`, więc etap 7 = `missing`. Inwentarz „bez
     czytania kodu” użytkownik odrzucił („chyba żartujesz”): AI już dwa razy pomyliło się na samych dokumentach.
   - Przyjęte: jednorazowy inwentarz — git log jako mapa, każde twierdzenie sprawdzone punktowo w kodzie i testach,
     ADR `Proposed` → `Accepted` po potwierdzeniu, `Implementation: done (<commit>; checked in code <data>: …)`;
     dalej stan rośnie tylko przez `/deliver`. Żadnego osobnego `stan.md`: tabela w `/product` to widok z ADR, W-n i
     git log.
   - Poprawione: `advisor-contract.md` reguła 3 i szablon ADR, `references/solution-architecture.md` reguła 7 i
     przykład, `product/SKILL.md` Method 1 i reguła 12; README „Records, not code review”.

3. **Czy ADR i work item (W-n) nie powinny być jednym rekordem?** Status: `applied` (0.14.1).
   - Decyzja (09.12.2026): zostają osobno; `advisor-contract.md` (Work item) tłumaczy dlaczego, a `progress.py --task`
     rysuje drugą tabelę zadań wg statusu z ADR lub `—` (widok, nie rekord); `SKILL.md` Method 4 oferuje board w trackerze.
   - Kontekst: dla jednej osoby dwa typy rekordów to narzut i źródło pogubienia „co zrobione, co w planie”.
   - Opcje: (a) tryb lekki — stan z ADR `Implementation` + git, W-n tylko dla pracy bez ADR lub większej niż jeden
     commit; (b) zostawić osobno i wyjaśnić w kontrakcie dlaczego (ADR po akceptacji się nie zmienia, W-n zmienia
     status; jedna decyzja → wiele zadań; zadania bez decyzji). Niezależnie: `/product` mógłby sam proponować board
     (`/product stores`, np. Todoist: sekcje proposed/ready/in progress/delivered, link do ADR), gdy użytkownik gubi
     się w stanie.
   - Gdzie: `advisor-contract.md` (Record types, Work item, ADR), `product/SKILL.md` (etap 7, bindings mode).

## 2026-12-08 · /product (proces projektowania aplikacji) · repo produktu użytkownika

4. **Brak kroku projektowania UX przed budową.** Status: `applied` (0.14.1).
   - Co się stało: proces 4 (spec) → 5 → 6 → 7 (budowa) nie ma UX; `ux-review` (etap 11/12) ocenia dopiero
     zbudowany produkt, a `product-spec` nie ma przepływów ani prototypu.
   - Przyjęte: dla produktu z UI po historyjkach główny przepływ (linia na ekran, każda z `S-n`), oferta klikalnego
     prototypu low-fi i 5-minutowy test z jednym prawdziwym użytkownikiem jako eksperyment `validate-product` przed
     etapem 5 (`behavior`, nie `stated intent`).
   - Poprawione: `references/product-spec.md` (objective, reguła 11, Method, output_format), `product/SKILL.md`
     (wiersz etapu 4, tabela stage files), `references/ux-review.md` (When to use: przegląd prototypu przed
     budową), `.apm/README.md`.

## 2026-12-08 · /model-picker · repo produktu użytkownika

5. **Picker nie bierze pod uwagę konstrukcji „wykonawca + advisor”.** Status: `open` (źródło skilla nie ustalone).
   - Źródło: to nie jest skill z tego repo ani z `syttem-rutyn`; `~/.claude/skills/model-picker` to zwykły katalog
     (bez git), a kopia w `plugins/synced/` pochodzi z „My Uploads” (claude.ai). Brak lokalnego klona do edycji.
   - Treść uwagi: `model-picker/SKILL.md` sekcja 1 (sprawdzić, czy advisor aktywny i jaki model), sekcja 3 (punkt
     „Executor + advisor”), sekcja 4 (pole **Advisor:**); nie liczyć advisora automatycznie na tańszy wybór.

## 2026-12-12 · /product (etapy 4 → 5 → 6) · repo produktu użytkownika (tryb szuflady)

Pełny opis zdarzeń jest w `skill-feedback/uwagi.md` tamtego repo; tu jest zasada, miejsce i status.

6. **Etap 5 proponował kształt aplikacji przed listą warstw i pytaniem o umiejętności.** Status: `applied` (0.15.0).
   - Poprawione: `references/solution-architecture.md` reguła 11, Method 1–2, przykład greenfield.

7. **Opcja przechowywania danych nie mówiła, kiedy dane giną.** Status: `applied` (0.15.0).
   - Poprawione: `references/solution-architecture.md` reguła 3.

8. **Cechy i ceny dostawców bez oficjalnej strony, także zdania „nie ma X”.** Status: `applied` (0.15.0).
   - Poprawione: `references/solution-architecture.md` reguła 4 (`not checked` w tabeli, `A`, gdy wybór od tego zależy).

9. **Prośba o akceptację ADR, gdy opcja użytkownika albo limit dostawcy nie były ocenione.** Status: `applied` (0.15.0).
   - Poprawione: `advisor-contract.md`, akapit ADR (jedno miejsce dla dwóch uwag); reguła 6 architektury na niego wskazuje.

10. **Brak zasad cache.** Status: `applied` (0.15.0).
    - Poprawione: `references/solution-architecture.md` reguła 9 i sekcja Caching w `solution.md`.

11. **Etap 5 zamknięty bez technologii backendu.** Status: `applied` (0.15.0).
    - Poprawione: `references/solution-architecture.md` reguła 12, `product/SKILL.md` wiersz etapu 5.

12. **Opcja odłożona wyglądała na odrzuconą.** Status: `applied` (0.15.0).
    - Poprawione: `references/solution-architecture.md` reguła 6 i sekcja Later w `solution.md`.

13. **Format mapy z paskiem postępu.** Status: `applied` już w 0.14.1 (punkt 1); sesja działała na zainstalowanej 0.14.0.

14. **Korekty skilla nie były zapisywane na bieżąco.** Status: `applied` (0.15.0, `advisor-contract:v5`).
    - Poprawione: `advisor-contract.md` reguła 8; miejsce zapisu wskazują instrukcje użytkownika albo repo.

15. **Ostrzeżenie wracało po odpowiedzi użytkownika.** Status: `applied` (0.15.0).
    - Poprawione: `product/SKILL.md` reguła 8 i Method 4.

16. **Dalsze kamienie milowe rozpisane zbyt szczegółowo przed budową.** Status: `applied` (0.15.0).
    - Przyjęte (doprecyzowanie użytkownika): duże klocki (architektura, dostawcy, zasady produktu) nadal omawiamy i
      zapisujemy z góry, także jako ADR; ograniczamy tylko szczegóły dalszych zadań.
    - Poprawione: `references/delivery-plan.md` reguły 2, 6 i 7, `product/SKILL.md` reguła 5 i wiersz etapu 6,
      `deliver/SKILL.md` reguła 2 (po kamieniu milowym powrót do etapu 6).

## 2026-12-12 · instalacja skilli przez APM · repo produktu użytkownika

17. **Skille z zewnątrz kopiowane ręcznie zamiast przez APM.** Status: `applied` w README („Keeping it current”).
    - Paczka nie ma już szablonu `AGENTS.md`, więc reguła działa dopiero po wklejeniu do `AGENTS.md` danego repo.

18. **Przejście z instalacji w repo na globalną zostawia martwe odsyłacze.** Status: `applied` w README („From a
    per-repository install to the global one”).
    - Otwarte poza tym repo: posprzątać `AGENTS.md` w repo produktu.

19. **`apm.yml` bez `targets` nie instaluje się na czystej kopii.** Status: `applied` w README i GUIDE.
    - Odtworzone na APM 0.19.0: „No harness detected”; z `targets: [claude]` instalacja przechodzi.

## 2026-12-12 · /deliver (pierwsze zadanie, dwa PR-y) · repo produktu użytkownika

20. **Komentarze i nazwy testów przepisane w języku zastanego kodu.** Status: `applied` (0.16.0).
    - Poprawione: `deliver/SKILL.md` reguła 1 (język z `AGENTS.md`; gdy go nie ma, propozycja przy akceptacji planu).
      Szablonu `AGENTS.md` ani `bootstrap` w paczce już nie ma (ADR-003).

21. **Design doc jako log rozmowy (cytaty, daty, nieaktualne kroki).** Status: `applied` (0.16.0).
    - Przyjęte: `Decisions` to obowiązujące zasady z powodem, tematami; zmieniona decyzja zastępuje poprzednią; `Tests`
      ma ostatni wynik. Zgodę na plan widać po `Next`. Wymóg cytatu usunięty, nie obudowany wyjątkiem.
    - Poprawione: `deliver/SKILL.md` reguły 3, 5, 7, 9, szkielet, EX 1–2; RETIRED w `check.sh`.

22. **Design doc opisywał tylko pierwszy z dwóch PR-ów i nie mówił, kiedy koniec.** Status: `applied` (0.16.0).
    - Poprawione: `deliver/SKILL.md` reguły 3 i 10, sekcja `Done when` w szkielecie; `code-reviewer` sprawdza
      jej dowody.

## 2026-12-13 · /socrates · repo produktu użytkownika

23. **Nauka kodu napisanego przez agenta: trasa danych zamiast funkcja po funkcji.** Status: `applied` (0.16.0).
    - `socrates/references/code-walkthrough.md`, od 0.17.0 poza paczką (uwaga 27).

## 2026-12-14 · /deliver i /socrates · praca bez przystanków i nauka na życzenie

24. **`/deliver` ma pracować sam i pytać tylko o decyzje.** Status: `applied` (0.16.0, ADR-008 `Proposed`).
    - Przyjęte: akceptacja planu to jedyna planowa pauza; kamień milowy idzie od razu do planu następnego zadania;
      lokalne commity na gałęzi zadania; push, PR i merge czekają; powiadomienie przy decyzji i na koniec.
      Lokalne commity bez pytania wycofane w 0.18.0 (uwaga 32).
    - Poprawione: `deliver/SKILL.md` reguły 2, 10, 12.

25. **Nauka tylko na życzenie: `/deliver W-1 nauka`.** Status: wycofane w 0.17.0 (uwaga 27).
    - `deliver` mówi kiedy (reguła 2), `socrates` jak (sekcja „Before implementing” i code walkthrough).

26. **`socrates` istniał tylko na jednym komputerze, poza gitem.** Status: wycofane w 0.17.0 (uwaga 27).
    - Przyjęte: trzeci skill paczki, apm ściąga go z GitHuba razem z `deliver`; bez pobierania w trakcie pracy.

27. **`socrates` i nauka nie należą do tej paczki.** Status: `applied` (0.17.0, ADR-008 `Proposed`).
    - `/deliver` buduje i nie odpowiada za naukę; tryb nauki to osobny skill, utrzymywany poza tym repo.
    - Usunięte: skill `socrates`, przełącznik `nauka` w `deliver/SKILL.md`, ich sprawdzenia w `check.sh` i `smoke.sh`.

## 2026-12-14 · /deliver (pierwsze zadanie, przegląd gotowego kodu) · repo produktu użytkownika

28. **Nowe pliki dokładane płasko do jednego folderu.** Status: `applied` (0.18.0).
    - Przyjęte: przed dodaniem pliku agent patrzy na folder i najpierw grupuje go według tematu, osobnym commitem
      z samym przeniesieniem; grupowanie spoza planu trafia do `Places` i raportu, bez pytania.
    - Poprawione: `deliver/SKILL.md` reguły 4 i 12, `code-reviewer` „PLACES AND SCOPE”.

29. **Raport nie mówił, na co patrzeć przy przeglądzie.** Status: `applied` (0.18.0).
    - Przyjęte: najwyżej trzy miejsca `plik:linia` z powodem, do tego co można pominąć i co tego pilnuje.
    - Poprawione: `deliver/SKILL.md` reguła 12 i EX 2.

30. **Układ kodu i konwencje wyszły dopiero przy czytaniu gotowego kodu.** Status: `applied` (0.18.0).
    - Przyjęte: akceptacja planu pokazuje drzewo folderów, co która warstwa może importować i nowe konwencje, ale
      tylko gdy zmiana je wprowadza.
    - Poprawione: `deliver/SKILL.md` reguła 3.

31. **Za skomplikowany kod od pierwszej wersji.** Status: `applied` (0.18.0).
    - Przyjęte: najpierw najprostsza wersja i to, co ją psuje; stare zabezpieczenia nie przechodzą z automatu.
      Zabezpieczenie przed utratą danych albo luką znika tylko wtedy, gdy nowy projekt obejmuje ten przypadek.
    - Poprawione: `deliver/SKILL.md` reguła 4, `code-reviewer` „SIMPLICITY”.

32. **Commity robione bez pytania: użytkownik nie wiedział, co się dzieje.** Status: `applied` (0.18.0).
    - Przyjęte: zmiany zostają niezacommitowane do „tak” użytkownika; raport wymienia proponowane commity, każdy
      jednym prostym zdaniem; przy kilku PR-ach raport i pytanie są po każdym z nich.
    - Poprawione: `deliver/SKILL.md` reguły 2, 4, 10 i 12; ADR-008 decyzje 1 i 2.

## 2026-12-15 · /deliver (W-3, część 2) · repo produktu użytkownika

33. **Sztywne „najwyżej trzy miejsca” do przeglądu.** Status: `applied` (0.18.1).
    - Co się stało: raport podał trzy miejsca do obejrzenia, choć zmiana była duża; użytkownik: liczba zależy od
      złożoności, nie od limitu. Zastępuje liczbę z uwagi 29.
    - Przyjęte: tyle miejsc, ile wymaga zmiana (jedno dla małej, kilka dla większej, nigdy cały diff), każde jako
      `plik:linia` z powodem, do tego co można pominąć i co tego pilnuje.
    - Poprawione: `deliver/SKILL.md` reguła 12, `scripts/check.sh` (reguły deliver), README, GUIDE, `.apm/README.md`.

34. **Po `delivered` zostały nieaktualne rekordy ze stanem pracy.** Status: `applied` (0.18.2).
    - Co się stało: po dostarczeniu zadania `Conversation state` planu dostawy dalej mówił „następne: to zadanie”;
      użytkownik: „znowu zapomniał zaktualizować”.
    - Przyjęte: przy przejściu na `delivered` skill w tym samym kroku aktualizuje każdy rekord, który podaje, co
      dalej: `Conversation state` planu dostawy i licznik kamienia milowego, a wiersz ADR w indeksie zgadza się z
      polem `Implementation`.
    - Poprawione: `deliver/SKILL.md` reguła 8, `scripts/check.sh` (reguły deliver).

## 2026-12-14 · /deliver, W-3 (repo `system-rutyn`)

12. **ADR został `Proposed`, a kod trafił na produkcję.** Status: `applied` (0.18.3).
    - Co się stało: przy prośbie o zgodę na merge i wdrożenie nikt nie zapytał o ADR `Proposed`, który zmiana wdrażała.
    - Poprawione: `deliver/SKILL.md` reguła 12 (przed push, PR lub merge każdy `Proposed` ADR do akceptacji, także przy
      późniejszej prośbie w tej samej sesji; odpowiedź zapisana przed merge).

## 2026-12-18 · /deliver i /product, W-4 (repo `system-rutyn`)

13. **Skill nie mówi, kiedy etap się skończył i można zrobić `/clear`.** Status: `applied` (0.18.3).
    - Co się stało: po zakończonym etapie rozmowa ciągnęła się z kontekstem poprzedniego etapu.
    - Poprawione: `deliver/SKILL.md` reguła 12 (po commitach: zapis stanu z rozmowy do design docu, potem `/clear` i
      `/deliver <slug>`, ponowny dobór modelu, gdy etap jest innego rodzaju); `product/SKILL.md` reguła 11 (po zapisaniu
      rekordu etapu zamiast „when the session grows long”). Granica „plan potwierdzony” pominięta: po planie `/deliver`
      pracuje bez zatrzymania do raportu, a dodatkowa pauza zmieniłaby przepływ.

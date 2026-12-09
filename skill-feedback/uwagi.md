# Uwagi do skilli

## 2026-12-08 · /product (mapa etapów) · repo produktu użytkownika (tryb szuflady)

1. **Pasek postępu i stany „done” nie pasują do produktu rozwijanego bez końca.** Status: `applied, not committed`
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

2. **Brak ścieżki „spisz stan wstecz” dla produktu zbudowanego przed rekordami.** Status: `applied, not committed`
   (0.14.1, `advisor-contract:v4`).
   - Co się stało: produkt (edytor + PDF) powstał przed `docs/product/`, więc etap 7 = `missing`. Inwentarz „bez
     czytania kodu” użytkownik odrzucił („chyba żartujesz”): AI już dwa razy pomyliło się na samych dokumentach.
   - Przyjęte: jednorazowy inwentarz — git log jako mapa, każde twierdzenie sprawdzone punktowo w kodzie i testach,
     ADR `Proposed` → `Accepted` po potwierdzeniu, `Implementation: done (<commit>; checked in code <data>: …)`;
     dalej stan rośnie tylko przez `/deliver`. Żadnego osobnego `stan.md`: tabela w `/product` to widok z ADR, W-n i
     git log.
   - Poprawione: `advisor-contract.md` reguła 3 i szablon ADR, `references/solution-architecture.md` reguła 7 i
     przykład, `product/SKILL.md` Method 1 i reguła 12; README „Records, not code review”.

3. **Czy ADR i work item (W-n) nie powinny być jednym rekordem?** Status: `applied, not committed` (0.14.1).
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

4. **Brak kroku projektowania UX przed budową.** Status: `applied, not committed` (0.14.1).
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

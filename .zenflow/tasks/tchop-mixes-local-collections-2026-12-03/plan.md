# Tchop: персональные локальные Mixes — вариант A

## Статус и маршрут

- Режим: качество. Основной исполнитель: GPT-6.2 Sol, reasoning medium; текущий маршрут достаточен для локальной additive SwiftData-схемы при отдельном ревью и file-backed проверке миграции.
- Основание: пользователь выбрал вариант A и поручил полный цикл разработки, обучение на процессе, merge/commit Pinned и отдельный PR Mixes.
- База: `main` содержит Pinned commit `32bf34831a2722cd3fe03aabfcc0c69079badb85`; удалённый `origin/main` подтверждён на этом SHA. Feature branch `codex/tchop-mixes-collections` создан от него.
- До начала реализации пользователь не ответил за 30 секунд на уточнение о членстве карточек/удалении, поэтому временно был принят обратимый safe default: одна FeedCard может входить в несколько Mixes, а удаление Mix удаляет только коллекцию и membership, сохраняя FeedCard. 2026-12-03 пользователь явно подтвердил оба правила.
- Pinned и его ранее зафиксированные проверки сохраняются без повторного запуска: изменение кода не менялось после успешного exact-candidate review и локальной приемки.

## Продуктовый контракт

- **Потребность:** пользователь собирает принадлежащие ему карточки ленты в собственные тематические подборки и быстро возвращается к ним.
- **Включено:** создать пустой Mix с названием; переименовать/удалить Mix; добавить в Mix существующую карточку активного пользователя; удалить карточку только из Mix; открыть карточку в существующем `NewsDestinationView`.
- **Владение:** данные локальны и изолированы по `AppUser.id`; никаких общих, серверных или синхронизируемых Mixes.
- **Источник карточек:** текущий `FeedCardStore` активного пользователя. Коллекция хранит только ID карточек, не копирует payload/media. Карточки показываются в существующем порядке ленты; Mixes — newest-first. Карточка может входить в несколько Mixes; пользователь подтвердил, что удаление Mix удаляет только коллекцию и membership, сохраняя карточки в ленте.
- **Состояния:** view state различает загрузку, content, настоящую пустоту и failure; ошибка первой загрузки никогда не изображается пустым списком. В пустом списке и пустом Mix есть полезные empty states; при отсутствии FeedCards picker показывает отдельную пустоту и не даёт добавить карточку. После failed load доступен явный Retry. При failed mutation опубликованное состояние неизменно, введённое имя/подтверждение сохраняются для повтора, ошибка локализуется через app error manager.
- **Ввод:** название trim-ится, пустое название отвергается, максимум 60 Swift `Character`s. Дубликат карточки внутри одной коллекции идемпотентен; карточка может входить в несколько Mixes.
- **Навигация:** новые optional поля маршрута Mixes позволяют открыть конкретный Mix/карточку; старые Codable-маршруты и `NavigationSnapshot` продолжают декодироваться. Восстановленный route различает загрузку, failed read с retry, доступный Mix и Mix, отсутствующий после успешной owner-scoped загрузки; только последнее состояние показывает локализованный unavailable state с возвратом на список. Старый generic detail route сохраняется. Версию snapshot не меняем без доказанной необходимости.
- **Не-цели:** подписки, публичные/командные подборки, backend/API, cloud sync, ручное изменение порядка, экспорт, карточки за пределами активной локальной ленты, новая аналитика.

## Инварианты изменения

- **Behavior:** реальный CRUD локальных коллекций и их membership, с открытием карточки в существующей детали.
- **Authority:** активный локальный пользователь; каждый fetch/mutation проверяет `ownerUserID`.
- **Producer/consumer:** `MixesViewModel` отправляет явные intents в Tchop-owned repository; экран отображает только persisted state и карточки из `FeedCardStore`.
- **State/time:** account activation загружает коллекции после активации FeedCardStore; sign-out очищает UI state. Запись в SwiftData завершается до публикации нового состояния.
- **Input/resources:** только существующие локальные карточки по ID; без копирования медиа/полного payload; все запросы ограничены owner и нужным Mix.
- **Failure:** view state различает loading/empty/content/failure; сбой load не приводит к empty, доступен retry. Failed write не меняет опубликованное состояние; введённое значение или delete-confirmation остаётся для повторного действия. Ошибка локализуется app error manager.
- **Compatibility:** текущая SwiftData schema не versioned и строится без явного `SchemaMigrationPlan`. Для этой задачи остаёмся на automatic migration только для compatible additive changes (новые модели, существующие поля не меняются); тестом открываем file-backed старый store с сохранёнными User/FeedCard данными. Будущие non-automatic изменения предваряются `VersionedSchema`/`SchemaMigrationPlan`. При ошибке миграции store не сбрасывается и не удаляется; она идёт в текущую bootstrap failure ветку (сейчас запуск завершается `fatalError`), этот bootstrap recovery gap будет раскрыт. Переход forward-only: downgrade/readability старой версией не подтверждаем; при отзыве релиза сохраняем store и делаем fix-forward, старый binary возвращается только после отдельной downgrade-проверки.
- **Consumers:** SwiftData schema/repository, lifecycle/composition, Mixes UI/routes, EN/RU ресурсные зеркала, unit/compatibility tests и UI journey.

## Критерии приемки продукта

1. Создание, переименование и удаление Mix сохраняются; пустое/некорректное имя не сохраняется и доступно из accessibility tree.
2. Добавление существующей карточки и удаление её из Mix отражаются после нового repository/store load; FeedCard и её медиа остаются в ленте.
3. Повторное добавление не создаёт дубль; одна FeedCard может входить в несколько Mixes. Удаление Mix удаляет только membership и сам Mix, FeedCard сохраняется.
4. Карточка открывает существующий detail route; старый MixesRoute и старый NavigationSnapshot остаются Codable-совместимыми. Восстановленный маршрут на удалённый/чужой Mix показывает локализованное unavailable state без раскрытия чужих данных и даёт вернуться к списку.
5. Пользователь A не видит Mixes/членства пользователя B при смене профиля; sign-out очищает показанные данные.
6. Ошибки чтения/записи не публикуют ложный успех, не превращаются в empty state, допускают явный retry и показывают локализованную обратную связь.
7. Отдельно пройдены пустой список Mixes, пустой Mix, отсутствие доступных карточек, failed initial read/retry, stale/чужой восстановленный route и основной путь: создать → добавить → открыть → вернуться → удалить карточку → переименовать → удалить Mix.
8. Все новые EN/RU Mixes keys присутствуют и совпадают между `PackagesInUse` / `PackagesForReuse` для соответствующего языка. В исходном наборе этих двух зеркал уже есть расхождения в несвязанных строках; задача их не синхронизирует.

## Критерии приемки процесса

- До первой строки feature-кода записаны продуктовый контракт, инварианты, источники, риски, файлы, checks и исключения.
- План проходит независимое read-only ревью до реализации; все P0–P2 и actionable P3 замечания разрешены до кода.
- Реализация идёт ограниченными итерациями максимум по 2–3 source-файла; одна `git diff --check` на согласованную итерацию.
- Каждая проверка непосредственно подтверждает инвариант; file-backed upgrade evidence не подменяется in-memory test.
- Полный финальный diff сверяется с контрактом; exact candidate проходит независимое read-only ревью; все P0–P2 устранены, P3 устранены либо явно раскрыты.
- Accessibility source review проверяет label/hint/traits, порядок focus, Dynamic Type layout, contrast, доступность ошибок валидации и target size не менее 44×44 pt; разрешённый iPhone Simulator flow проверяет EN/RU и увеличенный текст, где доступно. Actual VoiceOver остаётся `OMITTED_BY_USER`.
- Разрешённые unit/UI checks, оба Tchop app targets и нужные configurations собраны; common-use journey выполнен на iPhone Simulator iOS 18.2 и iOS 27, включая `ru_RU`.
- После исправлений повторены затронутые проверки; task handoff содержит точный SHA/статус/checks/ограничения; PR открыт на `main` и остаётся на review, без merge.
- Наблюдения о процессе отделены от продуктового результата. Повторно используемые правила не продвигаются из одной задачи: app/task-specific выводы остаются в этой задаче/Tchop; обобщение требует двух независимых реальных PR и явного одобрения пользователя.

## Источники и техническая карта

- Текущие canonical/repo rules, route и уровни документации перечитаны в этом worktree; Tchop `MANIFEST.md`, `PROJECT_CONTEXT.md`, `TchopApp/AGENTS.md`, content-card contract и local-feed persistence contract подтверждены для проекта `7aab0419-fa15-469e-96e7-9b84e21b321a`.
- SwiftData сейчас строится через `Schema([ChannelRecord, UserRecord, FeedCardRecord])` в `TchopApp/Persistence/AppDatabase.swift`; store локальный и не CloudKit.
- Cards в активном feed — локальные `FeedCard`s из `FeedCardStore`, изолированные по `ownerUserID`; `FeedCardRepository` располагается в `TchopApp/Repositories/AppContentRepository.swift`.
- Mixes сейчас placeholder в `TchopApp/Views/Tabs/MixesTabRootView.swift`; tabs имеют отдельный router, общая detail-форма — `NewsDestinationView`.
- Apple [SwiftData `ModelContainer` docs](https://developer.apple.com/documentation/swiftdata/modelcontainer): automatic migration поддерживается для совместимых schema changes; `SchemaMigrationPlan` нужен при изменениях за пределами automatic migration. Additive schema решение проверим на file-backed старом store до релизной приемки.
- Затронутые source areas: `TchopApp/Persistence/AppContentRecord.swift`, `AppDatabase.swift`, `TchopApp/Repositories/AppContentRepository.swift`, `TchopApp/ViewModels/AppShellViewModel.swift`, `TchopApp/App/AppDIContainer.swift`, `TchopApp/Views/ShellContentView.swift`, `TabContentView.swift`, `MixesTabRootView.swift`, `TchopApp/Navigation/TabRoutes.swift`; ресурсные mirrors EN/RU в обеих package trees; `TchopAppTests/NewsFeedViewModelTests.swift`; `TchopAppUITests/TchopAppUITests.swift`.

## План шагов

- [x] Сверить вложенную задачу, текущий worktree/branch/HEAD/dirty state и унаследованные Pinned PASS; записать Pinned commit/merge.
- [x] Создать отдельную feature branch от обновлённой `main`.
- [x] Выдержать 30 секунд на ответ о членстве/удалении; зафиксировать safe default и title limit до ревью. После реализации пользователь подтвердил правило many-to-many и сохранение FeedCard при удалении Mix.
- [x] Получить PASS независимого read-only ревью плана до изменения feature-кода; устранить все замечания до первой feature-правки.
- [x] Реализовать additive SwiftData record/repository и file-backed стар-schema migration/preservation/reopen check; при сбое не допустить reset/delete.
- [x] Подключить store/view model к активной сессии, create/rename/delete/add/remove flows и существующему detail route.
- [x] Добавить EN/RU copy, доступные controls/empty/error states, regression tests и end-to-end iPhone Simulator journey.
- [x] Запустить разрешённые проверки; исправить найденное перекрытие CTA при Accessibility Dynamic Type и повторить затронутые сценарии.
- [x] Перепроверить полный final diff и получить PASS независимого exact-candidate review; подтвердить разрешённые проверки.
- [x] Создать feature commit после staged diff check и independent review.
- [x] Проверить exact implementation HEAD относительно `main`, push branch и открыть PR в GitHub на `main` без merge.
- [x] Открыть PR #26 как non-draft для human review; статус open, не merged.
- [x] Зафиксировать task receipt отдельным documentation-only commit, push и повторно подтвердить remote PR head SHA.

## Follow-up по review findings — 2026-12-04

- [x] Различить failed FeedCard read и пустую ленту в card picker; добавить отдельный retry с перезагрузкой карточек.
- [x] Покрыть удаление заполненного Mix с сохранением FeedCard и членства карточки в другом Mix.
- [x] Открывать file-backed старую схему через production `AppDatabaseContainerFactory` с тестовым URL и production store name.
- [x] Повторить targeted regressions (3/3), полный suite на iOS 18.2/iOS 27 (183 passed, 0 failed, 1 explicitly skipped на каждой версии) и build matrix.
- [x] Зафиксировать исправления code commit `84bf9945b3a6db8961daa09001d6d4eeaa918934`, push в PR #26 и подтвердить, что PR открыт и не merged.

### Независимый review follow-up — 2026-12-04

- [x] Сохранить известные FeedCards при неудачном retry того же владельца и очищать проекцию до чтения нового владельца.
- [x] Показывать ошибку записи внутри активного Mixes sheet, пока пользователь может повторить действие; не запускать одновременно root alert.
- [x] Хранить в новом Mixes route только идентификаторы карточки/коллекции и разрешать текущий текст через FeedCardStore.
- [x] Обновить News/Pinned projection regression для сохранённой same-owner карточки после failed retry; не допускать стирания известного состояния.
- [x] Сбрасывать sheet-owned error и подавлять root alert до конца sheet dismissal, включая отложенное преобразование ошибки.
- [x] Добавить регрессии на повторный read failure, смену владельца, failed add/retry, dismiss до публикации ошибки и сериализацию route без текста.
- [x] Пройти 11 affected unit и 1 English UI journey на iPhone Simulator iOS 18.2 и iOS 27 после последних исправлений; полный suite повторно не запускался.
- [x] Получить independent exact-candidate re-review: PASS, actionable P0–P3 отсутствуют; проверен diff `dcad1bf1fa5c5d28b9d0e89e2038f250aae6b805` поверх `b0745f1ea83687bfbccd6a0ff8471427ef81cb0f`.
- [x] Сохранить review fixes двумя самостоятельными code commits: `0b4a6807fc6725b24400ab18d56c0171b7799f9d` (same-owner FeedCard retry, sheet feedback, ID-only route и их регрессии) и `c281a0b10cd5cfe12430448ef48f58690022a81e` (отложенная sheet-owned error после dismiss и cancellation regression). Task-state и receipt остаются в отдельных docs-only commits.
- [x] Записать app-neutral правило границ fix-batch commits в canonical `ENGINEERING_CHANGE_QUALITY_STANDARD.md`, обновить Quality Rule Catalog и опубликовать документационный commit `5cc70afa99e2d5145367d1ac223c8ffd81dfcb58`; remote `main` и `check_documentation_remote_state.py` подтвердили этот SHA.
- [x] Подтвердить, что разделение истории не изменило итоговое дерево файлов относительно сохранённого pre-split PR head; `git diff --check` для полного PR range прошёл. Ранее полученные 11 affected unit + 1 English UI journey на iOS 18.2 и iOS 27 переиспользуются; повторный прогон не нужен, код после PASS не менялся.
- [x] Переписанную историю отправить через `--force-with-lease`, ожидая прежний remote SHA `e851a6d29a6062bed672ab8911c33fd7fb20a54b`; затем GitHub PR и remote branch ref подтвердили head `abdde63e12ce4ec8f3721dae1370dae46fe9683b`. PR #26 открыт, non-draft, mergeable и не merged. Merge остаётся отдельным решением пользователя.
- **Уроки этой задачи:** read failure не должен уничтожать известное same-owner состояние; очистка обязательна на границе владельца до чтения. Ошибки должны отображаться в том sheet, где доступно повторное действие, и инвалидироваться при dismiss до восстановления root alert. Persisted routes должны содержать стабильные ID, а не копию текста FeedCard. При изменении инварианта обновлять и старые assertions, иначе исправленный runtime ломает тесты, закрепляющие прежнюю ошибку.

### Исправления по независимому аудиту от 2026-12-05

- [x] Сверить три замечания с diff PR #26 и независимо проверить план.
- [x] Связать текст ошибки, её идентификатор и цель повтора удаления в состоянии сессии. При новом действии инвалидировать предыдущую ошибку.
- [x] Считать доступные карточки по индексу ID ленты и дождаться завершения конкретной задачи в тесте отмены.
- [x] Перепроверить исправленный diff. Независимое статическое ревью прошло для source/test diff `b5a589c8dff12f39957ab50250a1f8dacc5f8d14` поверх `5cf59942`, открытых замечаний в исправленном диапазоне нет.
- [x] На iPhone Simulator iOS 18.2 и iOS 27 прошли по 13 unit-тестов и одному UI-сценарию Mixes на английском. TchopAppOcean Debug для Simulator собрался. UI со сбоем записи и полный suite после этой правки не запускались.
- [x] Подготовить отдельный коммит для этого набора. Подтверждение публикации точного SHA хранится в PR.
- **Урок для QC:** при ревью асинхронной ошибки проверять, переживают ли её текст и действие пересоздание экрана вместе. Для отрицательной асинхронной проверки сначала зафиксировать вход в отложенную операцию, затем дождаться её завершения перед утверждением об отсутствии результата. При проверке вычислений в UI учитывать объём работы на строку, даже если список ленивый.

## Реализация и проверка — 2026-12-03

- Additive SwiftData records и repository хранят только Mix metadata/card IDs; старый file-backed store открылся, сохранил User/Channel/FeedCard, повторно открылся с новой схемой. Тест прошёл в разрешённых Simulator прогонках.
- UI-only проверка на iOS 18.2 выявила, что empty-state CTA при Accessibility XXXL могла попасть под shell tab bar. Mixes root и detail теперь резервируют высоту нижней панели при accessibility Dynamic Type; затем large-text test прошёл.
- Независимое implementation review сначала нашло два дефекта: не было plural forms для EN/RU card count; вложенный card route мог показываться при отсутствующем Mix. Повторное ревью подтвердило эти исправления, затем выявило P3: неуспешное initial read на restored route ошибочно трактовалось как unavailable. Исправление ввело явные состояния `loading`, `loadFailed`, `available`, `unavailable`: Retry теперь остаётся доступен при read failure, а unavailable показывается только после успешной загрузки, не нашедшей доступный текущему пользователю Mix. Добавлен restored-route regression; EN/RU UI journey проверяет локализованную форму счётчика.
- Финальный review выявил P3 coverage gap для смены аккаунта/sign-out: реализация очищала состояние правильно, но отдельной регрессии перехода A → B → sign-out не было. Добавлен `MixesViewModel` regression с проверкой owner-scoped маршрута и отсутствия данных после sign-out; focused test прошёл 1/1 на iOS 18.2 и 1/1 на iOS 27.
- Ещё один P3 выявил malformed nested `newsRoute` без `collectionID`, который мог обойти owner check. В `routeAvailability` этот вариант теперь fail-closed как unavailable, а прежний generic route без вложенной карточки остаётся совместимым; restored-route regression прошла 1/1 на обеих версиях.
- Новые EN/RU plural resources в обеих package mirrors проходят `plutil -lint` и совпадают между corresponding package trees.
- До добавления account-transition regression и последнего route fail-closed hardening полный набор TchopAppTests + Mixes EN journey, RU journey и Accessibility XXXL прошёл 172/172 на iOS 18.2 и iOS 27.
- iOS 27 полный прогон превысил 300-секундный лимит ожидания XcodeBuildMCP, но завершённый result bundle подтвердил `result: Passed`, `passedTests: 172`, `failedTests: 0`, `skippedTests: 0`; bundle `test_sim_2026-12-03T20-44-20-799Z_pid6232_0e7f5db9.xcresult`. В нём также есть runtime warning из `FeedMediaPreviewRendererTests.swift` о QoS priority inversion; он не связан с Mixes и не провалил тесты.
- После финального route fail-closed hardening restored-route regression прошла 1/1 на iOS 18.2 и 1/1 на iOS 27. Тест A → B → sign-out прошёл 1/1 на обеих версиях до последнего route-only hardening; account transition logic при нём не менялась.
- Последняя build matrix на iOS 27 Simulator: `TchopApp` Debug (focused test builds) и Release, `TchopAppOcean` Debug и Release — PASS.
- Новые Mixes строки совпадают между EN mirrors и между RU mirrors; исходная проверка обнаружила unrelated baseline divergence между двумя package trees, который намеренно оставлен вне задачи.
- iPad, физическое устройство и actual VoiceOver — `OMITTED_BY_USER`.

## Разрешения и исключения

- Пользователь явно поручил commit + merge Pinned и feature A с подготовкой PR. Pinned был объединён fast-forward в локальную и удалённую `main`; удалённая `main` подтверждена на `32bf34831a2722cd3fe03aabfcc0c69079badb85`.
- Разрешены task-local feature tests, iOS builds и iPhone Simulator common-use checks в рамках качества полного процесса. Выбранные runtimes: iOS Simulator 18.2 и iOS 27.
- iPad, физическое устройство и реальный VoiceOver исключены и должны отмечаться `OMITTED_BY_USER`, не PASS. Никаких runtime installations, dependency changes, signing/archive/TestFlight/App Store.
- PR Mixes будет создан, но не слит.

## Process evaluation record

Заполнять наблюдаемыми фактами после каждого этапа: ясность требований/вопросов, чему послужило исследование, исправления после review, пересдачи проверок, задержки/неиспользованные evidence, исключённые проверки и достаточность KB. Не утверждать, что модель обучилась. Не переносить повторно используемые нормы в canonical KB из единственного PR.

### Независимое ревью плана — 2026-12-03

- Раунд 1: 2×P2 и 3×P3. P2: явно определить additive migration, ошибку bootstrap/downgrade/fix-forward; разделить loading error и настоящий empty state, предусмотреть retry и сохранение ввода/подтверждения. P3: согласовать many-to-many default; описать unavailable state для восстановленного route к отсутствующему Mix; дать конкретные accessibility criteria.
- Корректировки: политика forward-only/fix-forward без reset/delete и явная residual bootstrap gap; loading/content/empty/failure + retry без optimistic success; доступность и 44×44 pt source gate; many-to-many и удаление только Mix/membership; unavailable state для чужого/удалённого route с тестовым критерием.
- Повторная проверка: рецензент подтвердил закрытие обоих P2; после устранения stale-copy замечания по P3-критериям получил и подтвердил финальный актуальный файл.
- Итоговый финальный план-ревью: PASS; остаточных finding нет. Feature-код до этого вердикта не менялся.

### Независимый implementation review — 2026-12-03

- Первый read-only review нашёл P2 в plural localization для счётчика и P3 в restored nested Mixes/card route. Иные actionable findings не отмечены.
- Исправления: EN/RU plural resources на уровне соответствующих языковых правил, runtime plural formatting, сохранение `collectionID` во вложенном card route, проверка доступности коллекции до отображения detail и regression coverage для restored snapshot.
- Повторные проверки после fixes: полный 172-case suite на iOS 18.2 и iOS 27; четыре app/configuration builds на iOS 27; UI plural assertion обеих локалей; все `.stringsdict` прошли plist lint.
- После второго review устранен P3 по ошибке загрузки восстановленного route и повторно пройдены полные suite/build matrix. Финальный review нашёл coverage gap A → B → sign-out и fail-open malformed nested route; оба закрыты и покрыты focused regressions. Повторное независимое review всего candidate, task plan/handoff и четырёх `.stringsdict` завершилось PASS без actionable P0–P3. Reviewer запускал только статический read-only анализ; тестовые PASS — из отдельных XcodeBuildMCP прогонов.

### Независимый follow-up audit — 2026-12-05

- Sol 6.2 нашёл P2 ложноположительной проверки нижнего края body и Dynamic Type gap; также P3 в hit target CTA, preview bootstrap, async test waiters, single-pass feed projections и optional accent label. Исправления внесены в один code commit `fbe529cfd59c333aa814e75bdd7da71544168bda`; повторный review полного кандидата закончен PASS без P0–P3.
- Проверки после фиксов: 12 MixesViewModel tests на iOS 27; repository/migration 3/3 на iOS 18.2 и iOS 27; EN/RU Mixes journey по 1/1 на каждой версии; Accessibility XXXL 1/1 на каждой версии; TchopAppOcean Debug build на каждой версии. Полный suite не запускался.
- Наблюдаемая корректировка процесса: сначала accessibility query по контейнеру не совпал с фактическим AX tree, а длинная строка и точное совпадение конца label были нестабильны на XXXL. Финальная UI-проверка использует body по ID, короткий fixture и измеряемый frame для панели; тело detail имеет измеренную высоту больше 150 pt и остаётся выше нижнего chrome после прокрутки. Нельзя засчитывать ложноположительный geometry check; проверять реальный target и измеренную границу.
- Повторно используемое правило commit-batch уже опубликовано в canonical Documentation Vault. Не заявлять об обучении модели; наблюдения этого PR остаются task-local и требуют независимого подтверждения перед promotion в reusable baseline.

### PR review corrections — 2026-12-06

- [x] Ограничить Debug AX geometry marker явным `TCHOP_UI_TEST_MODE` — commit `9c5921e`.
- [x] Сделать route/picker error и empty states прокручиваемыми; резервировать нижний chrome для pushed routes при accessibility Dynamic Type — commit `9aa98dad`.
- [x] Отличать недоступную карточку в сохранившейся подборке от недоступной коллекции, дать возврат ровно на одну ступень, добавить EN/RU текст в активный и reuse package resource trees — commit `55ca0fac`.
- [x] Запустить затронутые тесты и Debug builds на iOS 18.2 и iOS 27; проверить четыре локализационных файла и полный diff.
- [x] Отправить три code-fix commits в PR #26 и сверить live head `55ca0fac`.
- [ ] Дождаться отдельного ревью текущего PR от пользователя; не запускать ручные Simulator acceptance journeys до пользовательского сигнала, что багов нет.

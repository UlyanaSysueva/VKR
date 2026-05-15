# Aurora Music Player

Музыкальный плеер для ОС Аврора с поддержкой локальной музыки и интеграцией с Jamendo API.

## Структура проекта

```
MAurora/
├── src/
│ ├── main.cpp
│ ├── database/
│ │ ├── database.h
│ │ └── database.cpp
│ ├── viewmodels/
│ │ ├── player.h
│ │ ├── player.cpp
│ │ ├── playlistmanager.h
│ │ ├── playlistmanager.cpp
│ │ ├── recommendationmanager.h
│ │ └── recommendationmanager.cpp
│ └── services/
│ ├── jamendoapi.h
│ ├── jamendoapi.cpp
│ ├── localmusic.h
│ ├── localmusic.cpp
│ ├── filedownloader.h
│ └── filedownloader.cpp
├── qml/
│ ├── MAurora.qml
│ ├── pages/
│ │ ├── AboutPage.qml
│ │ ├── JamendoPage.qml
│ │ ├── LibraryPage.qml
│ │ ├── LocalMusicPage.qml
│ │ ├── LyricsPage.qml
│ │ ├── MainPage.qml
│ │ ├── PlaylistPage.qml
│ │ ├── PlaylistsPage.qml
│ │ ├── RecommendationsPage.qml
│ │ └── SavedTracksPage.qml
│ └── components/
│ ├── BottomPlayerBar.qml
│ ├── PlayerControls.qml
│ ├── PlaylistPickerDialog.qml
│ ├── TrackDelegate.qml
│ └── TrackInfoDialog.qml
└── ru.maurora.MAurora.pro
```

## Сборка в Aurora SDK

1. Откройте проект в Aurora SDK
2. Выберите комплект сборки (aarch64, armv7hl или x86_64)
3. Нажмите "Собрать проект" (Ctrl+B)

## Возможности

-🎵 Локальная музыка (MP3, FLAC, AAC, OGG, WAV и др.)
-🌐 Jamendo API (бесплатная музыка)
-📁 Плейлисты
-💾 Сохранение треков
-🔀 Shuffle и Repeat

## Исправления

### Версия0.1.2
- Удалены ссылки на несуществующие QML-страницы (`PlayerPage.qml`, `PlaylistDetailPage.qml`)
- Исправлена навигация из нижнего плеера
- Исправлена логика определения текущего трека в страницах списка (по `trackId`)
- Синхронизировано скачивание и поиск локальных файлов по `trackId`
- Добавлен `rowId` в данные треков плейлиста для корректного удаления
- Актуализирована структура проекта в README

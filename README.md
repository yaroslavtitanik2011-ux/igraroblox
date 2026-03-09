# Roblox: Forest Berry Collector

Небольшая реалистичная игра в стиле Roblox, где игрок гуляет по лесу и собирает ягоды.

## Что реализовано
- Процедурный лес: деревья, кусты, камни, травяной рельеф.
- Ягодные кусты с `ProximityPrompt` (клавиша **E**) для сбора.
- Система очков `Berries` у каждого игрока (`leaderstats`).
- Автовосстановление ягод через таймер после сбора.
- Базовая атмосфера реалистичного леса: туман, солнце, Ambient, Bloom и ColorCorrection.

## Как запустить в Roblox Studio
1. Создай новый **Baseplate** проект в Roblox Studio.
2. Включи `Explorer` и `Properties`.
3. Скопируй `src/ServerScriptService/ForestGame.server.lua` в `ServerScriptService`.
4. (Опционально) Скопируй `src/StarterPlayer/StarterPlayerScripts/PlayerImmersion.client.lua` в `StarterPlayerScripts`.
5. Нажми **Play**.

## Игровой цикл
- Игрок появляется на полянке в центре леса.
- Бродит по лесу и собирает ягоды с кустов.
- После сбора ягоды временно исчезают и потом вырастают снова.

## Настройка
В начале `ForestGame.server.lua` можно изменить:
- `WORLD_SIZE` — размер леса;
- `TREE_COUNT`, `BUSH_COUNT`, `ROCK_COUNT` — плотность окружения;
- `BERRY_RESPAWN_TIME` — время восстановления ягод;
- `BERRIES_PER_PICK` — количество очков за сбор.

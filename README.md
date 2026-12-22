# Saxe Engine

A Friday night Funkin' Engine

## Requirements

- Haxe
- HaxeFlixel
- Lime
- OpenFL

## status

[![Build Saxe](https://github.com/andreferrita-del/FNF-Saxe-Engine-Joyunous/actions/workflows/Build.yml/badge.svg)](https://github.com/andreferrita-del/FNF-Saxe-Engine-Joyunous/actions/workflows/Build.yml)

## Install

```bash
haxelib setup
haxelib install lime
haxelib install openfl
haxelib install flixel
haxelib run lime setup
haxelib run lime setup flixel
```

## Windows

```bash
haxelib run lime test Project.xml windows
```

## Android

Install Android SDK and configure Lime:

```bash
haxelib run lime setup android
haxelib run lime test Project.xml android
```

## Controls

- UP / W: Previous option
- DOWN / S: Next option
- ENTER / SPACE: Confirm
- ESC: Return
- Touch: Tap menu options

## Current features

- Main menu
- Keyboard navigation
- Basic touch navigation
- Placeholder states
- Engine configuration

## Included content

- Joyunous: a playable Freeplay song with its converted chart, vocals, and Wormhole BI character assets.

## Planned

- PlayState
- Conductor
- Note system
- Sustain notes
- Scoring
- Health system
- Character system
- Stage system

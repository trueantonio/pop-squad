# Pop Squad

Co-op bubble-busting arcade game inspired by Pang! with Vampire Survivors-style progression.

## Estructura del Proyecto

```
res://
├── autoloads/           # Singletons globales
│   ├── GameManager.gd   # Estado de partida, XP, nivel, score
│   ├── InputManager.gd  # Input 1-2 jugadores (teclado + gamepad)
│   └── AudioManager.gd  # Audio pooling, música, SFX
├── scenes/
│   ├── main_menu/       # Pantalla principal
│   ├── character_select/# Selección de personajes
│   ├── hud/             # HUD in-game
│   └── gameplay/
│       ├── player/      # Cowboy, Emo, PlayerBase
│       ├── bubbles/     # Bubble (física rebote, split)
│       ├── blocks/      # Bloques destructibles
│       ├── level.tscn   # Nivel principal
│       └── test_gameplay.tscn  # Prueba rápida
├── scripts/
│   ├── components/      # Componentes reutilizables
│   ├── net/             # Networking Steam (futuro)
│   └── utils/           # Utilidades
├── resources/
│   ├── levels/          # Datos de niveles (.tres/.json)
│   ├── upgrades/        # Definiciones de mejoras
│   └── characters/      # Stats base
├── shaders/             # Hurt flash, screen bounds
├── ui/                  # Theme
└── assets/              # (Tus sprites, audio, fuentes)
```

## Controles

| Acción | Jugador 1 | Jugador 2 | Gamepad |
|--------|-----------|-----------|---------|
| Mover | A / D / W / S | ← / → / ↑ / ↓ | Stick Izq |
| Saltar | Espacio | Shift Der | A / ☐ |
| Dash | Shift Izq | Ctrl Der | B / ○ |
| Atacar | J | Enter | X / □ |
| Habilidad | K | Backspace | Y / △ |
| Revivir | Mantener W/↑ | Mantener ↑ | Mantener ↑ |
| Pausa | Esc | Start | Start |

## Cómo probar

1. Abre el proyecto en **Godot 4.7.2**
2. Ejecuta la escena principal (`main_menu.tscn`) o la prueba directa (`test_gameplay.tscn`)
3. En `test_gameplay.tscn`:
   - **F1**: Spawnea burbuja de prueba
   - **Esc**: Volver al menú

## Personajes (Placeholders)

- **Cowboy (Vaquero)**: Revólver, Disparo Perforante (habilidad), Rodillazo (dash)
- **Emo**: Magia teledirigida, Zona Ralentización (habilidad), Parpadeo (dash teleport)

## Próximos pasos (Fase 1)

- [x] Estructura de carpetas y autoloads
- [x] InputManager (1-2 jugadores)
- [x] GameManager (XP, nivel, score, timer)
- [x] PlayerBase (movimiento, salto, dash, ataque arriba, habilidad)
- [x] Cowboy & Emo con stats y habilidades base
- [x] Bubble (3 tamaños, física rebote, split, XP, drops)
- [x] Level principal + HUD básico
- [x] Menú principal + Selección personajes
- [ ] Reemplazar placeholders gráficos por tus assets
- [ ] TileMap con colisiones reales (sólidos, frágiles, mágicos, escaleras)
- [ ] Proyectiles con colisión real vs burbujas
- [ ] Sistema de revive (tumba + casteo 3s)
- [ ] Level-up UI (3 choices, pausa sincronizada)
- [ ] Drops funcionales (reloj, TNT, babosa, arena, corazón, estrella, gema, arma)

## Assets necesarios (tú los haces)

```
assets/
├── sprites/
│   ├── characters/
│   │   ├── cowboy/        # idle, run, jump, dash, attack, ability, death, revive, reload
│   │   └── emo/           # idle, run, jump, dash, attack, ability, death, revive
│   ├── bubbles/
│   │   ├── large.png      # 96x96px
│   │   ├── medium.png     # 56x56px
│   │   └── small.png      # 32x32px
│   ├── projectiles/
│   │   ├── bullet.png
│   │   ├── magic.png
│   │   └── piercing.png
│   ├── drops/
│   │   ├── clock.png
│   │   ├── tnt.png
│   │   ├── slime.png
│   │   ├── hourglass.png
│   │   ├── heart.png
│   │   ├── star.png
│   │   ├── gem.png
│   │   └── weapon.png
│   ├── xp_orb.png
│   ├── tomb.png
│   ├── blocks/
│   │   ├── solid.png
│   │   ├── fragile.png
│   │   ├── magic.png
│   │   ├── ladder.png
│   │   └── spikes.png
│   └── ui/
│       ├── heart_full.png
│       ├── heart_empty.png
│       └── pause_icon.png
├── audio/
│   ├── music/
│   │   ├── menu.ogg
│   │   ├── level_1.ogg
│   │   └── boss.ogg
│   └── sfx/
│       ├── shoot_cowboy.ogg
│       ├── shoot_emo.ogg
│       ├── bubble_pop_large.ogg
│       ├── bubble_pop_medium.ogg
│       ├── bubble_pop_small.ogg
│       ├── xp_pickup.ogg
│       ├── level_up.ogg
│       ├── dash.ogg
│       ├── hurt.ogg
│       ├── revive.ogg
│       ├── game_over.ogg
│       └── drop_spawn.ogg
└── fonts/
    └── main_font.ttf
```

## Referencia rápida de código

### Spawn burbuja en nivel
```gdscript
var bubble = Bubble.new()
bubble.size = 3  # 3=Grande, 2=Mediana, 1=Pequeña
bubble.global_position = Vector2(960, 200)
add_child(bubble)
```

### Aplicar upgrade a jugador
```gdscript
player.apply_upgrade({
    "type": "stat",
    "stat": "speed",
    "value": 0.1
})
```

### Señales principales (GameManager)
- `level_started(level_index)`
- `level_completed(level_index, score, time_remaining)`
- `xp_changed(current, next)`
- `level_up_ready(choices)`
- `player_died(player_index)`
- `player_revived(player_index)`
- `game_over()`

## Networking (Steam) - Futuro

Ver `scripts/net/` para implementación P2P vía Steam Networking Sockets.
Arquitectura: Host autoritario, simulación determinista con semilla compartida.
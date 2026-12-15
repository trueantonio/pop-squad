# Game Design Document - Pop Squad

**Versión:** 1.0  
**Motor:** Godot 4.7.2  
**Género:** Arcade / Acción / Cooperativo  
**Plataforma:** PC (Steam)  
**Jugadores:** 1-2 (Cooperativo local/online via Steam)

---

## 1. Visión General

**Pop Squad** es un homenaje moderno al clásico *Pang!* (1990) con mecánicas cooperativas, progresión tipo *Vampire Survivors* y personajes asimétricos. Dos jugadores (o uno solo) deben eliminar burbujas rebotantes en pantallas fijas 16:9, recogiendo experiencia y power-ups para sobrevivir oleadas cada vez más caóticas.

**Pilares del diseño:**
- **Cooperación obligatoria:** Revivir al compañero, combinar habilidades, compartir XP.
- **Progresión por partida:** Sistema de nivelado con elecciones de mejoras (roguelite ligero).
- **Personajes asimétricos:** Estilos de juego distintos que fomentan sinergias.
- **Arcade puro:** Controles simples, muerte en un toque, puntuación, contrarreloj.

---

## 2. Personajes

### 2.1 Vaquero (Cowboy) — "El Pistolero del Oeste"
| Atributo | Valor |
|----------|-------|
| **Arma principal** | Revólver (disparo hacia arriba, cadencia media, penetración 1) |
| **Habilidad especial** | **Disparo Perforante** — Carga un tiro que atraviesa N burbujas y bloques destructibles |
| **Dash** | *Rodillazo* — Invulnerabilidad breve, rompe bloques "blandos" al impactar |
| **Estética** | Sombrero, poncho, botas, revólver oxidado. Paleta: marrones, naranjas, ocres. |
| **Rol** | DPS consistente, control de crowds lineal, rompebloques físico. |

### 2.2 Emo — "El Hechicero Melancólico"
| Atributo | Valor |
|----------|-------|
| **Arma principal** | Proyectil mágico (disparo hacia arriba, cadencia alta, homing ligero) |
| **Habilidad especial** | **Zona de Ralentización** — Crea un campo circular que reduce velocidad de burbujas y proyectiles enemigos |
| **Dash** | *Parpadeo* — Teletransporte corto (ignora colisiones), deja estela que daña burbujas pequeñas |
| **Estética** | Flequillo, ropa negra/rosa, cristales flotantes. Paleta: púrpuras, rosas, grises, efectos de partícula "glitch". |
| **Rol** | Control de zona, kiting, burst en área, utilidad defensiva. |

### 2.3 Tabla comparativa de stats base

| Stat | Vaquero | Emo |
|------|---------|-----|
| Velocidad movimiento | 1.0 | 1.0 |
| Velocidad dash | 1.2x | 1.5x (teleport) |
| Cooldown habilidad | 12s | 18s |
| Duración habilidad | 3s | 5s |
| Daño base ataque | 1 | 1 |
| Alcance ataque | Medio | Medio-Largo (homing) |

> **Nota:** Stats se modifican con mejoras de nivel.

---

## 3. Sistema de Burbujas

### 3.1 Jerarquía de tamaños

```
BURBUJA GRANDE (Tamaño 3)
    │
    ├── Golpe → Se divide en 2 BURBUJAS MEDIANAS (Tamaño 2)
    │
BURBUJA MEDIANA (Tamaño 2)
    │
    ├── Golpe → Se divide en 2 BURBUJAS PEQUEÑAS (Tamaño 1)
    │
BURBUJA PEQUEÑA (Tamaño 1)
    │
    ├── Golpe → MUERE + Suelta ORBE DE EXPERIENCIA (XP) + Chance de DROP
```

### 3.2 Comportamiento físico
- **Sin gravedad:** Flotan libremente.
- **Movimiento:** Velocidad constante + rebote en bordes de pantalla y bloques sólidos.
- **Velocidad base por tamaño:** Grande < Mediana < Pequeña (las pequeñas son más rápidas y erráticas).
- **Rebote:** Ángulo de incidencia = ángulo de reflexión (física de billar simple).
- **Colisión con jugadores:** Muerte instantánea → Estado "Tumba" (ver §6).

### 3.3 Spawning inicial por nivel
- Nivel 1: 1 Grande
- Nivel 2: 2 Grandes
- Nivel 3: 1 Grande + 2 Medianas
- Nivel 4+: Combinaciones aleatorias con más burbujas y velocidad base +10% por nivel.

### 3.4 Orbes de Experiencia (XP)
- **Apariencia:** Pequeña esfera brillante (color según personaje que la recoge o neutra).
- **Valor:** Tamaño 1 = 10 XP, Tamaño 2 = 25 XP, Tamaño 3 = 50 XP (al dividirse no dan XP, solo al morir la pequeña).
- **Compartida:** XP va a **pool común**. Ambos jugadores suben de nivel al mismo tiempo.
- **Recogida:** Automática al contacto (radio de imán pequeño).

---

## 4. Sistema de Progresión (Nivelado estilo Vampire Survivors)

### 4.1 Curva de XP
| Nivel | XP Requerida (Acumulada) |
|-------|--------------------------|
| 1 | 0 |
| 2 | 100 |
| 3 | 250 |
| 4 | 450 |
| 5 | 700 |
| 6 | 1000 |
| 7 | 1350 |
| 8 | 1750 |
| 9 | 2200 |
| 10 | 2700 |
| ... | Fórmula: `nivel² * 25 + nivel * 50` |

### 4.2 Subida de nivel
1. Se pausa el juego (timeScale = 0).
2. Aparece UI modal con **3 opciones aleatorias** (de un pool por personaje + pool común).
3. Ambos jugadores **deben elegir** (pueden elegir lo mismo o diferente).
4. Se aplica la mejora instantáneamente.
5. Juego reanuda.

### 4.3 Pool de mejoras (ejemplos)

#### Comunes (ambos)
- +10% Velocidad movimiento
- +15% Velocidad ataque
- +1 Carga de Habilidad (máx 3)
- -15% Cooldown Habilidad
- +Radio imán XP
- **Vampirismo:** 5% curar al compañero al matar burbuja (máx 1/partida)
- **Imán global:** XP atrae a ambos jugadores

#### Vaquero
- **Disparo Triple:** Revólver dispara 3 proyectiles en abanico (centro, ±15°)
- **Balas Explosivas:** Impacto crea explosión pequeña (daño a burbujas adyacentes)
- **Ricochet:** Proyectiles rebotan 1 vez en paredes
- **Cargador Extendido:** +2 disparos antes de recargar (recarga automática 1.5s)
- **Rodillazo Explosivo:** Dash deja mina que explota al contacto

#### Emo
- **Misiles Teledirigidos:** Proyectiles tienen homing fuerte
- **Zona Amplificada:** Habilidad aumenta radio 50% y duración 2s
- **Parpadeo Ofensivo:** Dash daña en línea recta entre origen y destino
- **Cristal Resonante:** Matar burbuja pequeña crea onda de choque
- **Alma Gemela:** Proyectiles atraviesan 1 burbuja extra

### 4.4 Mejoras "Legendarias" (raro, 1 por partida máx)
- **Dualidad:** Ambos obtienen la habilidad especial del otro (cooldown compartido).
- **Fusión:** Ataque combinado manteniendo botón ambos jugadores → Rayo horizontal que limpia pantalla.
- **Tiempo Detenido:** Próximo reloj de tiempo dura el doble.

> **Nota:** Pool completo de mejoras, rarezas, balanceo numérico y sinergias se concretarán en fase de implementación (Fase 3).

---

## 5. Power-ups / Drops

Suelten las burbujas pequeñas al morir (chance base 15%, modificable por mejoras).

| Drop | Efecto | Duración | Visual |
|------|--------|----------|--------|
| ⏱ **Reloj** | Congela TODAS las burbujas (movimiento + división) | 5s | Reloj dorado, pantalla con viñeta azul |
| 💣 **TNT** | Explota: daña TODAS las burbujas en pantalla (1 golpe cada una) | Instantáneo | TNT rojo, onda de choque visual |
| 🐌 **Babosa** | Ralentiza burbujas 50% | 8s | Babosa verde, estela de partículas lentas |
| ⏳ **Arena** | Añade +15s al temporizador del nivel | Instantáneo | Reloj de arena azul |
| ❤️ **Corazón** | Revive compañero instantáneamente si está en tumba | Instantáneo | Corazón rojo pulsante |
| ⭐ **Estrella** | Invulnerabilidad + velocidad x1.5 | 6s | Estrella amarilla, aura brillante |
| 💎 **Gema** | Bonus score x2 por 10s | 10s | Gema morada, números de score dorados |
| 🔫 **Arma** | Cambia arma temporal (Vaquero: Escopeta / Emo: Rayo) | 10s | Icono de arma |

> **Regla:** Máx 3 drops activos simultáneos en pantalla. Los más antiguos desaparecen al aparecer el 4º.
>
> **Nota:** Valores exactos (duraciones, chances, efectos numéricos) se afinarán en fase de implementación (Fase 4).

---

## 6. Sistema de Vida, Muerte y Revive

### 6.1 Muerte
- **1 toque = Muerte instantánea** (burbuja o proyectil enemigo futuro).
- El jugador se convierte en **Tumba** (sprite estático con lápida + nombre).
- La tumba tiene **colisión** (bloquea burbujas y jugadores).
- **Temporizador de revive:** 30s máximo (si no reviven, Game Over para ese jugador).

### 6.2 Revive (Cooperativo)
| Método | Condición | Tiempo |
|--------|-----------|--------|
| **Casteo** | Compañero mantiene **ARRIBA** sobre la tumba | 3 segundos continuos (interrumpible si recibe daño o se mueve) |
| **Drop Corazón** | Compañero recoge drop ❤️ | Instantáneo |

### 6.3 Consecuencias
- **1 jugador muerto:** El vivo puede seguir. Si completa nivel → ambos avanzan (el muerto revive con 1 HP al iniciar siguiente nivel).
- **2 jugadores muertos:** **Game Over** → Reinicio del nivel actual (pierden mejoras de esa partida, conservan meta-progresión futura).
- **Single Player:** 1 vida extra (configurable). Al morir → Game Over nivel.

---

## 7. Controles y Movimiento

### 7.1 Esquema de controles (Gamepad / Teclado)

| Acción | Teclado P1 | Teclado P2 | Gamepad |
|--------|------------|------------|---------|
| Mover Izquierda | A | ← | Stick Izq / D-Pad |
| Mover Derecha | D | → | Stick Izq / D-Pad |
| Subir (escalar) | W | ↑ | Stick Izq / D-Pad |
| Bajar | S | ↓ | Stick Izq / D-Pad |
| Salto | Espacio | Shift Derecho | A / ☐ |
| Dash | Shift Izq | Ctrl Derecho | B / ○ |
| Atacar | J | Enter | X / □ |
| Habilidad Especial | K | Backspace | Y / △ |
| Revive (casteo 3s) | Mantener W/↑ sobre tumba | Mantener ↑ sobre tumba | Mantener Stick Arriba / D-Pad Arriba |
| Menú Pausa | Esc | Start | Start / ☰ |

### 7.2 Detalles de movimiento
- **Salto:** Altura fija, gravedad arcade. Coyote time 0.1s, jump buffer 0.1s.
- **Dash:** Distancia fija (4 tiles), i-frames 0.2s, cooldown 0.8s.
- **Escalar:** Solo en tiles marcados "Ladder/Vine". Velocidad 60% movimiento horizontal.
- **Atacar:** **Solo hacia arriba** (como Pang!). Proyectil sale de posición `player.global_position + Vector2(0, -16)`.
- **Habilidad:** Se activa al soltar botón (tap) o mantener (hold para apuntar/cargar si aplica).

---

## 8. Bloques / Terreno

### 8.1 Tipos de bloques

| Tipo | Colisión Burbujas | Colisión Jugadores | Rompible | Por quién |
|------|-------------------|-------------------|----------|-----------|
| **Sólido** | Sí | Sí | No | — |
| **Semisólido** (plataforma) | Sí (rebote) | Solo desde arriba | No | — |
| **Frágil** | Sí | Sí | Sí | Vaquero (Dash/Disparo Perforante) |
| **Mágico** | Sí | Sí | Sí | Emo (Habilidad/Parpadeo Ofensivo) |
| **Indestructible** | Sí | Sí | No | — |
| **Escalera/Enredadera** | No (atravesable) | Sí (escalar) | No | — |
| **Pinchos** | No | Muerte | No | — |

> **Nota:** Detalles finos (vida bloques, partículas al romper, interacciones exactas) se concretarán en fase de implementación (Fase 4).

### 8.2 Diseño de niveles
- Cada nivel = 1 pantalla fija 1920x1080 (16:9).
- **Límites:** Rectángulo de la pantalla (como Pang!). Burbujas rebotan en bordes; jugadores no salen de pantalla.
- Layout de bloques hecho a mano (TileMap) por nivel.
- Bloques frágiles/mágicos colocados estratégicamente para rutas alternativas y combos.

---

## 9. Estructura de Nivel y Flujo de Partida

```
┌─────────────────────────────────────┐
│         PANTALLA TÍTULO             │
│  • Jugar (1 Jugador)                │
│  • Cooperativo Local (2P)           │
│  • Cooperativo Online (Steam)       │
│  • Opciones / Créditos              │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│      SELECCIÓN DE PERSONAJE         │
│  P1: [Vaquero] [Emo] [Random]       │
│  P2: [Vaquero] [Emo] [Random]       │
│  (Lock-in tras 3s o botón)          │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│         NIVEL 1                     │
│  ┌───────────────────────────────┐  │
│  │ HUD: Tiempo | Score | Nivel   │  │
│  │ XP Bar (compartida)           │  │
│  │ Vidas/P1/P2 | Habilidad CD    │  │
│  └───────────────────────────────┘  │
│                                     │
│  [Gameplay: Burbujas, Bloques,      │
│   Drops, Revives, Level Up]         │
│                                     │
│  Victoria: 0 burbujas en pantalla   │
└──────────────┬──────────────────────┘
               ▼
┌─────────────────────────────────────┐
│      PANTALLA ENTRE NIVELES         │
│  • Recoger XP/Drops restantes       │
│  • Ver stats (kills, time, score)   │
│  • "Siguiente Nivel" (auto 5s)      │
└──────────────┬──────────────────────┘
               ▼
        (Repite hasta Nivel 10+)
               ▼
┌─────────────────────────────────────┐
│        PANTALLA VICTORIA            │
│  • Score final + Bonus tiempo       │
│  • Desbloqueos (cosméticos, etc.)   │
│  • Volver al menú / Reintentar      │
└─────────────────────────────────────┘
```

### 9.2 Temporizador por nivel
- **Base:** 120s (Nivel 1), -5s por nivel (mín 60s).
- **Arena (Drop):** +15s.
- **Game Over por tiempo:** Ambos mueren → Reinicio nivel.

### 9.3 Puntuación (Score)
| Acción | Puntos |
|--------|--------|
| Burbuja Grande | 100 |
| Burbuja Mediana | 250 |
| Burbuja Pequeña | 500 |
| Drop recogido | 100 |
| Revive compañero | 500 |
| Nivel completado | 1000 + (Tiempo restante × 10) |
| Sin morir (nivel) | 2000 bonus |
| Combo kills (rápido) | x1.5, x2, x3... |

---

## 10. Multijugador Online (Steam)

### 10.1 Arquitectura
- **P2P via Steam Networking Sockets** (GodotSteam / Steamworks.NET wrapper).
- **Host = Jugador 1** (crea lobby). Jugador 2 se une via invite/Steam Overlay.
- **Determinismo:** Inputs sincronizados (rollback simple o frame-delay 2-3 frames).
- **Estado autoritario en Host:** Posiciones, burbujas, drops, RNG (semilla compartida).

### 10.2 Sincronización crítica
| Entidad | Método |
|---------|--------|
| Jugadores | Inputs + corrección posición cada 5 frames |
| Burbujas | Simulación determinista (misma semilla + mismos inputs) |
| Drops | Spawneados por Host, notificados a cliente |
| Level Up / UI | Pausa sincronizada (Host envía "pause", cliente confirma) |
| Revive | Evento RPC fiable |

### 10.3 Fallbacks
- **Desincronización > 5 frames:** Re-sync completo (Host reenvía estado).
- **Latencia > 200ms:** Aumentar frame-delay a 4-5.
- **Desconexión:** Pausa 10s → si no reconecta → Host puede botear IA simple o Game Over.

### 10.4 Single Player "Offline"
- Mismo código, sin red. Opción "Jugar Solo" crea lobby local sin Steam.

---

## 11. Interfaz de Usuario (UI/UX)

### 11.1 HUD In-Game (16:9, anclado a bordes)
```
┌────────────────────────────────────────────────────────────┐
│  ⏱ 01:23    SCORE: 12,450    NIVEL 3          [PAUSA]     │
│  ══════════════════════════════════════════════════════════════ │
│  P1 ❤❤❤  [Vaquero]  ●●○○ Habilidad: 8.2s                  │
│  P2 ❤❤    [Emo]      ●○○○ Habilidad: 12.0s                │
│  ████████████████████████████  XP: 340/450 (Nv.4)          │
└────────────────────────────────────────────────────────────┘
```

### 11.2 Menú Level Up (Modal, centrado)
- Fondo semitransparente negro (0.8 alpha).
- 3 cartas grandes con: Icono, Nombre, Descripción, Rareza (color borde).
- Navegación: Stick/Teclas → Confirmar.
- **Timer 10s** → Auto-elegir aleatoria si no eligen.

### 11.3 Pantalla Tumba (Jugador muerto)
- Overlay grisáceo en mitad pantalla del jugador muerto.
- Texto: "ESPERANDO REVIVE... 2.3s" / "MANTÉN ARRIBA PARA REVIVIR (3s)"
- Barra de progreso circular sobre la tumba (visible para ambos).
- Compañero ve contorno brillante en la tumba.

---

## 12. Audio y Feedback

### 12.1 Sonidos clave
- **Disparo Vaquero:** *Bang* seco, eco western.
- **Disparo Emo:** *Whoosh* mágico, tono ascendente.
- **Burbuja divide:** *Pop* grave → *Pop* agudo (por tamaño).
- **Burbuja muere:** *Chime* brillante (drop XP).
- **Drop aparece:** *Ding* característico por tipo.
- **Level Up:** *Fanfarria* ascendente + pause sound.
- **Revive:** *Campana* cálida.
- **Game Over:** *Silencio* → *Game Over jingle* triste.

### 12.2 Visual Feedback (Game Feel)
- **Screen shake:** 0.15s en muerte, 0.05s en golpe burbuja grande.
- **Hit pause:** 0.02s (frame freeze) al matar burbuja.
- **Partículas:** Burbujas estallan en "gotas" de su color; XP = partículas brillantes hacia jugadores.
- **Trails:** Dash deja estela; Emo deja estela "glitch".
- **UI Juice:** Barras XP con easing elástico; números de score flotan y escalan.

---

## 13. Meta-Progresión (Fuera de partida)

*Para futuras expansiones, no MVP:*
- **Moneda:** "Lágrimas" / "Pepitas de oro" ganadas por score.
- **Tienda:** Skins, sombreros, efectos de dash, trail colors.
- **Logros Steam:** "Revive 50 veces", "Nivel 10 sin morir", "Mata 1000 burbujas con TNT".
- **Leaderboards:** Score por nivel, Speedrun tiempo total.

---

## 14. Especificaciones Técnicas (Godot 4.7.2)

### 14.1 Estructura de carpetas propuesta
```
res://
├── autoloads/
│   ├── GameManager.gd          # Estado global, nivel actual, score, XP
│   ├── SteamManager.gd         # Wrapper Steam (lobbies, P2P, invites)
│   ├── InputManager.gd         # Mapeo inputs, acciones, vibración
│   ├── AudioManager.gd         # Bus master, SFX, música, pooling
│   └── SaveManager.gd          # Config, meta-progresión, settings
├── scenes/
│   ├── main_menu/
│   ├── character_select/
│   ├── gameplay/
│   │   ├── level.tscn          # Nodo raíz nivel (contiene todo)
│   │   ├── player/
│   │   │   ├── cowboy.tscn
│   │   │   ├── emo.tscn
│   │   │   └── player_base.gd  # Clase base común
│   │   ├── bubbles/
│   │   │   ├── bubble.gd       # Clase base burbuja (tamaño, física)
│   │   │   ├── bubble_large.tscn
│   │   │   ├── bubble_medium.tscn
│   │   │   └── bubble_small.tscn
│   │   ├── drops/
│   │   │   ├── drop.gd
│   │   │   └── [drop_types].tscn
│   │   ├── blocks/
│   │   │   ├── block.gd
│   │   │   └── [block_types].tscn
│   │   ├── xp_orb.tscn
│   │   ├── tomb.tscn
│   │   └── level_transition.tscn
│   ├── level_up_ui/
│   ├── hud/
│   ├── pause_menu/
│   └── game_over/
├── resources/
│   ├── levels/                 # .tres o .json definiciones de niveles
│   ├── upgrades/               # Recursos de mejoras (data-driven)
│   └── characters/             # Stats base por personaje
├── scripts/
│   ├── components/             # Mixins: DashComponent, AttackComponent, etc.
│   ├── net/                    # RPCs, sincronización, rollback
│   └── utils/
├── assets/
│   ├── sprites/
│   ├── audio/
│   ├── fonts/
│   └── shaders/
└── project.godot
```

### 14.2 Nodos clave y arquitectura

**PlayerBase (CharacterBody2D)**
- Variables: `stats`, `current_upgrades`, `cooldowns`, `is_dead`, `tomb_node`.
- Funciones: `move()`, `jump()`, `dash()`, `attack()`, `use_ability()`, `die()`, `revive()`.
- Señales: `on_dash`, `on_attack`, `on_ability`, `on_death`, `on_revive`.

**Bubble (RigidBody2D modo Kinematic / CharacterBody2D custom)**
- Propiedades: `size_enum`, `velocity`, `base_speed`, `hp = 1`.
- Funciones: `split()`, `die()`, `bounce(wall_normal)`.
- **Física custom:** `velocity = velocity.bounce(normal)` en `_physics_process`.

**Level (Node2D raíz)**
- Gestiona: `bubble_count`, `timer`, `spawn_drops()`, `check_victory()`, `handle_level_up()`.
- Referencias: `player1`, `player2`, `hud`, `tilemap`, `bubble_spawner`.

### 14.3 Red (Steam) - Autoload SteamManager
```gdscript
# Señales clave
signal lobby_created(lobby_id)
signal lobby_joined(lobby_id)
signal player_connected(steam_id)
signal player_disconnected(steam_id)
signal host_migration(new_host_id)

# RPCs (fiables salvo inputs)
@rpc("any_peer", reliable=true, transfer_mode=RELIABLE)
func rpc_player_input(inputs: Dictionary, frame: int): ...

@rpc("authority", reliable=true)
func rpc_bubble_split(bubble_id: int, new_bubble_ids: Array[int]): ...

@rpc("authority", reliable=true)
func rpc_drop_spawned(drop_type: int, position: Vector2): ...

@rpc("authority", reliable=true)
func rpc_level_up_choices(choices: Array[Dictionary]): ...

@rpc("authority", reliable=true)
func rpc_player_died(player_index: int): ...

@rpc("authority", reliable=true)
func rpc_revive_player(player_index: int, method: String): ...
```

### 14.4 Determinismo RNG
- Semilla compartida al crear lobby: `seed = hash(lobby_id + timestamp)`.
- `RandomNumberGenerator` instanciado por nivel con esa semilla.
- Todos los spawns, drops, choices de level up derivan de ese RNG.

### 14.5 Rendimiento objetivo
- 60 FPS estables en hardware modesto (GTX 1050 / integrado moderno).
- Máx ~200 burbujas simultáneas (pooling obligatorio).
- Pooling: Burbujas, XP Orbs, Drops, Partículas, Proyectiles.

---

## 15. Roadmap / Hitos de Desarrollo

| Fase | Entregable | Tiempo est. |
|------|------------|-------------|
| **0. Setup** | Proyecto Godot, Git, Steam SDK, CI básico | 1 semana |
| **1. Core Single Player** | Movimiento, salto, dash, ataque arriba, 1 personaje, burbujas (3 tamaños, split, física), 1 nivel, HUD básico, win/lose | 3-4 semanas |
| **2. Segundo Personaje** | Emo con sus stats, arma, habilidad, dash distinto. Selección personaje. | 2 semanas |
| **3. Sistema XP + Level Up** | XP pool compartido, UI level up (3 choices), 10-15 mejoras implementadas. | 2-3 semanas |
| **4. Drops + Bloques** | 8 drops, 6 tipos bloques, tilemaps 5 niveles de prueba. | 2 semanas |
| **5. Revive + Tombas** | Muerte, tumba, revive por presencia/casteo/corazón, Game Over 2P. | 1-2 semanas |
| **6. Multijugador Steam** | Lobby create/join, P2P, sincronización inputs/burbujas/drops/levelup, host migration básico. | 3-4 semanas |
| **7. Polish & Juice** | Partículas, screen shake, hit pause, SFX, música, animaciones UI, transiciones. | 2-3 semanas |
| **8. Contenido** | 15-20 niveles diseñados, balanceo, curvas dificultad, leaderboards locales. | 2-3 semanas |
| **9. QA / Bugfix / Build** | Testing online, edge cases, builds Steam, store page prep. | 2 semanas |
| **TOTAL MVP** | | **~20-26 semanas** |

---

## 16. Preguntas Abiertas / Decisiones Pendientes

1. **¿Arma Vaquero recarga?** (Sí: cargador 6 balas, recarga 1.5s automática / manual).
2. **¿Habilidad Vaquero "Disparo Perforante" es hold-to-charge o tap?** (Tap: dispara inmediato perforante; Hold: mira dirección? No, solo arriba → Tap con cooldown).
3. **¿Burbujas pueden colisionar entre sí?** (No, se atraviesan → menos caos, más legible. Opcional: "burbujas empujan burbujas" como difficulty modifier).
4. **¿Número máximo de burbujas en pantalla?** (Hard cap 200 para rendimiento).
5. **¿Progresión meta (desbloqueos) en MVP?** (No, solo cosméticos post-lanzamiento).
6. **¿Gamepad rumble en eventos clave?** (Sí: muerte, dash, level up, revive).
7. **¿Idiomas?** (ES/EN al menos; sistema i18n desde inicio).
8. **¿Accesibilidad?** (Remapeo total, modo daltonismo, tamaño UI escalable, auto-revive opcional SP).

---

## 17. Referencias e Inspiración

| Juego | Qué tomamos |
|-------|-------------|
| **Pang! / Buster Bros.** | Core loop: burbujas dividiéndose, ataque solo arriba, bloques, tiempo, drops. |
| **Vampire Survivors** | Level up con 3 choices, XP compartida, power fantasy progresiva. |
| **Bubble Bobble** | Coop 2P, pantalla fija, burbujas/enemigos rebotando, revives. |
| **Cuphead** | Parry/dash i-frames, estética dibujada a mano, dificultad justa. |
| **Enter the Gungeon** | Dodge roll (dash), armas distintas, drops, secretos. |
| **Steamworks P2P** | Referencia técnica para lobby + relay. |

---

---

**Documento vivo:** Actualizar conforme se tomen decisiones en desarrollo.  
**Próximo paso:** Crear prototipo técnico (Fase 1) con `PlayerBase`, `Bubble`, física de rebote y split en una escena test.

# PokéTibia Invasion System

Sistema modular de invasões para PokéTibia com:

- Facções configuráveis
- Waves progressivas
- Boss waves
- NPCs support/healer
- Escalonamento automático de dificuldade
- Spawn seguro (sem house/PZ)
- Progresso global da wave
- Sistema genérico baseado em configuração

---

# Features

## Dynamic Difficulty Scaling

Cada cidade pode possuir sua própria dificuldade:

```lua
difficulty = 3
```

A dificuldade é escalada automaticamente por wave:

```text
Wave 1 = 3.00x
Wave 2 = 3.45x
Wave 3 = 3.90x
Wave 4 = 4.35x
```

O sistema aplica scaling em:

- HP
- Offense
- Defense
- Vitality
- Special Attack

---

## Support NPCs

NPCs podem ser marcados como suporte:

```lua
["Rocket Medic"] = {
    support = true,

    pokemons = {
        "Chansey",
        "Blissey",
        "Wigglytuff"
    }
}
```

Support NPCs:

- Curam aliados automaticamente
- Utilizam heal e potion
- Possuem cooldown
- Não spawnam por padrão
- São controlados por wave

---

## Boss Waves

Uma wave pode ser configurada como boss:

```lua
[4] = {
    amount = 20,
    boss = true
}
```

O boss:

- Spawnará no centro da invasão
- Pode spawnar mobs ao redor
- Pode ter support NPCs configurados

Exemplo:

```lua
[4] = {
    amount = 20,
    boss = true,

    support = {
        ["Rocket Medic"] = 5
    }
}
```

---

## Safe Spawn System

O sistema impede spawn em:

- Houses
- Protection Zones (PZ)

Apenas tiles válidos são utilizados.

---

## Wave Progress Broadcast

O sistema envia mensagens globais automáticas:

```text
Team Rocket invaded Saffron City!

Wave 1 started!

Wave 1 - Team Rocket:
10/10 remaining (0 defeated)

Wave 1 - Team Rocket:
6/10 remaining (4 defeated)
```

---

# Installation

## Required Files

Adicione os arquivos:

```text
data/lib/invasion_system.lua
data/lib/invasion_factions_config.lua
data/lib/invasion_cities_config.lua
data/npc/scripts/invasion_npc.lua
```

Também será necessário possuir os XML dos NPCs.

---

## Important: NPC Name Matching

Os nomes do config **DEVEM** ser idênticos ao XML do NPC.

### Correct

Config:

```lua
["Rocket Medic"] = {
    support = true
}
```

XML:

```xml
<npc name="Rocket Medic">
```

### Wrong

Config:

```lua
["Rocket Medic"]
```

XML:

```xml
<npc name="rocket medic">
```

Mesmo uma letra diferente impedirá o spawn do NPC.

---

# Custom Core Requirement

Este sistema requer uma pequena modificação no core.

O `doCreateNpc()` foi alterado para permitir override do script do NPC.

## Custom Signature

```lua
doCreateNpc(name, position, extended, scriptOverride)
```

Exemplo usado pelo sistema:

```lua
doCreateNpc(
    name,
    pos,
    true,
    "invasion_npc.lua"
)
```

Isso força qualquer NPC spawnado pela invasão a utilizar:

```text
invasion_npc.lua
```

independentemente do script definido no XML.

## Why?

Sem isso seria necessário:

- Duplicar XMLs
- Criar NPCs exclusivos para invasão
- Manter dezenas de arquivos redundantes

Com o override, qualquer NPC existente pode participar do sistema de invasão sem duplicação.

---

# Configuration

## Cities

Arquivo:

```text
invasion_cities_config.lua
```

Exemplo:

```lua
saffron = {
    displayName = "Saffron City",

    difficulty = 3,

    areas = {
        {
            name = "center",
            from = {x = 1026, y = 1060, z = 7},
            to   = {x = 1038, y = 1072, z = 7}
        }
    }
}
```

### Parameters

| Parameter | Description |
|------------|-------------|
| displayName | Nome exibido |
| difficulty | Multiplicador base |
| areas | Áreas válidas de spawn |

---

## Factions

Arquivo:

```text
invasion_factions_config.lua
```

Exemplo:

```lua
rocket = {
    id = 1,
    displayName = "Team Rocket",

    boss = "Giovanni",

    npcs = {

        ["Rocket Grunt"] = {
            pokemons = {
                "Koffing",
                "Ekans"
            }
        },

        ["Rocket Medic"] = {
            support = true,

            pokemons = {
                "Chansey",
                "Blissey"
            }
        }
    },

    waves = {
        [1] = {
            amount = 10
        },

        [2] = {
            amount = 15
        },

        [3] = {
            amount = 17,

            support = {
                ["Rocket Medic"] = 5
            }
        },

        [4] = {
            amount = 20,
            boss = true,

            support = {
                ["Rocket Medic"] = 5
            }
        }
    }
}
```

---

## Wave Parameters

| Parameter | Description |
|------------|-------------|
| amount | Total de NPCs |
| boss | Define boss wave |
| support | NPCs support extras |

---

# Commands

## Start invasion

```text
/invasion rocket saffron
```

Formato:

```text
/invasion <faction> <city>
```

Exemplos:

```text
/invasion rocket saffron
/invasion hunters celadon
```

---

## Stop invasion

```text
/invasion stop
```

Finaliza imediatamente:

- Invasão atual
- Waves
- Storages globais

---

# Dependencies

Este sistema depende de funções comuns em PokéTibia.

### Required

```lua
doCreateNpc()
doCreateMonsterNick()
getCreatureSummons()
getSpectators()
getClosestFreeTile()
getTileInfo()
getTilePzInfo()
```

Também utiliza:

```lua
setGlobalStorageValue()
getGlobalStorageValue()
addEvent()
```

---

# Notes

- Exclusivo para PokéTibia
- NPC XML é obrigatório
- Nome do XML e config precisam ser idênticos
- Support NPC não spawnam automaticamente
- Boss waves podem ter support
- Spawn protegido contra PZ/House
- O sistema utiliza override de script do NPC no core

---

# Example

Iniciar invasão:

```text
/invasion rocket saffron
```

Parar invasão:

```text
/invasion stop
```

Resultado esperado:

```text
Team Rocket invaded Saffron City!

Team Rocket Wave 1 started!

Wave 1 - Team Rocket:
10/10 remaining (0 defeated)
```

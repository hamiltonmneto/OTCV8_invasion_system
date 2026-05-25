if _G.InvasionFactions then
    return
end

InvasionFactions = InvasionFactions or {}

InvasionFactions = {

    -- =====================================================
    -- TEAM ROCKET
    -- =====================================================
    rocket = {
        id = 1,
        displayName = "Team Rocket",

        boss = "Giovanni",

        npcs = {

            ["Rocket Grunt"] = {
                pokemons = {
                    "Koffing",
                    "Rattata",
                    "Ekans"
                }
            },

            ["Rocket Elite"] = {
                pokemons = {
                    "Weezing",
                    "Electabuzz",
                    "Golbat"
                }
            },

            ["Giovanni"] = {
                pokemons = {
                    "Rhyhorn",
                    "Nidoking",
                    "Persian"
                }
            },

            ["Rocket Medic"] = {
                support = true,

                pokemons = {
                    "Chansey",
                    "Blissey",
                    "Wigglytuff"
                },

                healSpells = {
                    "Softboiled",
                    "Healarea",
                    "Milk Drink"
                },

                potions = {
                    12347, -- super
                    12348, -- great
                    12345  -- hyper
                }
            },
        },

        waves = {
            [1] = { amount = 10 },
            [2] = { amount = 15 },
            [3] = { amount = 17, support = {["Rocket Medic"] = 5} },
            [4] = {
                support = {["Rocket Medic"] = 5},
                amount = 20,
                boss = true
            }
        }
    },

    -- =====================================================
    -- HUNTERS
    -- =====================================================
    hunters = {
        id = 2,
        displayName = "Hunters",

        boss = "Bruno",

        npcs = {

            ["Hunter"] = {
                pokemons = {
                    "Hoodeasy",
                    "Hoodmedium",
                    "Hoodhard"
                }
            },

            ["Wingeon Master"] = {
                pokemons = {
                    "Hoodeasyf",
                    "Hoodmediumf",
                    "Hoodhardf"
                }
            },

            ["Max"] = {
                pokemons = {
                    "Hoodexpert",
                    "Hoodexpertf",
                    "Hoodlendary"
                }
            },

            ["Bruno"] = {
                pokemons = {
                    "Machamp",
                    "Hitmonlee",
                    "Onix"
                }
            }
        },

        waves = {
            [1] = { amount = 4 },
            [2] = { amount = 7 },
            [3] = {
                amount = 12,
                boss = true
            }
        }
    },

    -- =====================================================
    -- POLICE
    -- =====================================================
    police = {
        id = 3,
        displayName = "Police Force",

        boss = "Sabrina",

        npcs = {

            ["Police Officer"] = {
                pokemons = {
                    "Growlithe",
                    "Arcanine",
                    "Electabuzz"
                }
            },

            ["Nurse Joy"] = {
                support = true,

                pokemons = {
                    "Chansey",
                    "Blissey"
                },

                healSpells = {
                    "Recover",
                    "Healarea"
                }
            },

            ["Commander Officer"] = {
                pokemons = {
                    "Kadabra",
                    "Hypno",
                    "Jynx"
                }
            },

            ["Sabrina"] = {
                pokemons = {
                    "Alakazam",
                    "Mr. Mime",
                    "Hypno"
                }
            }
        },

        waves = {
            [1] = { amount = 4 },
            [2] = { amount = 8 },
            [3] = {
                amount = 12,
                boss = true
            }
        }
    },

    -- =====================================================
    -- HALLOWEEN
    -- =====================================================
    pumpkin = {
        id = 4,
        displayName = "Pumpkin Horde",

        boss = "Pumpkin Guard",

        npcs = {

            ["Pumpkin"] = {
                pokemons = {
                    "Gastly",
                    "Shuppet",
                    "Misdreavus"
                }
            },

            ["Pumpkin Elite"] = {
                pokemons = {
                    "Haunter",
                    "Banette",
                    "Gengar"
                }
            },

            ["Pumpkin Guard"] = {
                pokemons = {
                    "Gengar",
                    "Dusclops",
                    "Umbreon"
                }
            }
        },

        waves = {
            [1] = { amount = 5 },
            [2] = { amount = 8 },
            [3] = {
                amount = 14,
                boss = true
            }
        }
    }
}
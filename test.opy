#!suppressWarnings w_ow2_rule_condition_chase
#!suppressWarnings w_wait_until

settings {
    "main": {
        "description": "Chill / Kill Bases (by shifterest)\r\n» TEST VERSION",
        "modeName": "★ Chill Bases · Updated! ★"
    },
    "lobby": {
        "allowPlayersInQueue": true,
        "enableMatchVoiceChat": true,
        "team1Slots": 6,
        "team2Slots": 6,
        "spectatorSlots": 12,
        "returnToLobby": "never"
    },
    "gamemodes": {
        "ffa": {
            "enablePerks": true,
            "enabledMaps": [
                "workshopExpanseNight"
            ],
            "scoreToWin": 5000
        },
        "general": {
            "gamemodeStartTrigger": "immediately",
            "heroLimit": "off",
            "respawnTime%": 50,
            "spawnHealthPacks": "enabled"
        }
    }
}

#!include "script/variables.opy"
#!include "script/subroutines.opy"
#!include "script/enums.opy"
#!include "script/macros.opy"

#!include "rules/abilities.opy"
#!include "rules/backup.opy"
#!include "rules/base.opy"
#!include "rules/cameras.opy"
#!include "rules/dream.opy"
#!include "rules/huds.opy"
#!include "rules/init.opy"
#!include "rules/keyboard.opy"
#!include "rules/loops.opy"
#!include "rules/moderator.opy"
#!include "rules/mount.opy"
#!include "rules/orb.opy"
#!include "rules/stasis.opy"
#!include "rules/player.opy"
#!include "rules/special.opy"
#!include "rules/unbound.opy"
#!include "rules/update.opy"
#!include "rules/uno.opy"


rule "— Overrides":
    

rule "— Debug HUD":
    @Disabled
    @Event eachPlayer

    eventPlayer.isPlayingUno = true

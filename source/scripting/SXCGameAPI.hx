
package scripting;

import PlayState;
import characters.Character;
import flixel.FlxCamera;

class SXCGameAPI
{
    static function number(value:SXCValue):Float
    {
        return switch (value)
        {
            case VNumber(v): v;
            default: throw "SXC API: Expected a number.";
        };
    }

    static function string(value:SXCValue):String
    {
        return switch (value)
        {
            case VString(v): v;
            default: throw "SXC API: Expected a string.";
        };
    }

    static function bool(value:SXCValue):Bool
    {
        return switch (value)
        {
            case VBool(v): v;
            default: throw "SXC API: Expected a boolean.";
        };
    }

    static function character(state:PlayState, name:String):Character
    {
        if (state == null)
            return null;

        return switch (name.toLowerCase())
        {
            case "bf", "boyfriend", "player":
                state.boyfriend;

            case "dad", "opponent":
                state.dad;

            case "gf", "girlfriend":
                state.gf;

            default:
                null;
        };
    }

    static function camera(state:PlayState, name:String):FlxCamera
    {
        if (state == null)
            return null;

        return switch (name.toLowerCase())
        {
            case "game", "camgame":
                state.camGame;

            case "hud", "camhud":
                state.camHUD;

            case "other", "camother":
                state.camOther;

            default:
                null;
        };
    }

    static function register(
        interpreter:SXCInterpreter,
        name:String,
        minArgs:Int,
        maxArgs:Int,
        callback:Array<SXCValue>->SXCValue
    ):Void
    {
        interpreter.environment.define(
            name,
            SXCValue.VNative(
                new SXCNativeFunction(
                    name,
                    minArgs,
                    maxArgs,
                    callback
                )
            )
        );
    }

    static function getNote(state:PlayState, index:Int):Note
    {
        if (state == null || state.notes == null)
            return null;

        if (index < 0 || index >= state.notes.members.length)
            return null;

        return state.notes.members[index];
    }

    public static function install(
        interpreter:SXCInterpreter,
        state:PlayState
    ):Void
    {
        // -----------------------------------------
        // GAME
        // -----------------------------------------

        register(interpreter, "getSongName", 0, 0, function(args)
        {
            if (PlayState.SONG == null)
                return SXCValue.VString("");

            return SXCValue.VString(PlayState.SONG.song);
        });

        register(interpreter, "getSongBPM", 0, 0, function(args)
        {
            return SXCValue.VNumber(
                PlayState.SONG == null ? 0 : PlayState.SONG.bpm
            );
        });

        register(interpreter, "getSongSpeed", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.songSpeed);
        });

        register(interpreter, "setSongSpeed", 1, 1, function(args)
        {
            state.songSpeed = number(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "getSongPosition", 0, 0, function(args)
        {
            return SXCValue.VNumber(Conductor.songPosition);
        });

        register(interpreter, "getBeat", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.curBeat);
        });

        register(interpreter, "getHealth", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.health);
        });

        register(interpreter, "setHealth", 1, 1, function(args)
        {
            state.health = number(args[0]);
            state.health = Math.max(0, Math.min(2, state.health));
            return SXCValue.VNull;
        });

        register(interpreter, "getScore", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.songScore);
        });

        register(interpreter, "setScore", 1, 1, function(args)
        {
            state.songScore = Std.int(number(args[0]));
            return SXCValue.VNull;
        });

        register(interpreter, "getCombo", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.combo);
        });

        register(interpreter, "setCombo", 1, 1, function(args)
        {
            state.combo = Std.int(number(args[0]));
            return SXCValue.VNull;
        });

        register(interpreter, "getMisses", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.songMisses);
        });

        register(interpreter, "getSicks", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.sicks);
        });

        register(interpreter, "getGoods", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.goods);
        });

        register(interpreter, "getBads", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.bads);
        });

        register(interpreter, "getShits", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.shits);
        });

        register(interpreter, "isPracticeMode", 0, 0, function(args)
        {
            return SXCValue.VBool(state.practiceMode);
        });

        register(interpreter, "isCPUControlled", 0, 0, function(args)
        {
            return SXCValue.VBool(state.cpuControlled);
        });

        register(interpreter, "isEndingSong", 0, 0, function(args)
        {
            return SXCValue.VBool(state.endingSong);
        });

        register(interpreter, "isDownScroll", 0, 0, function(args)
        {
            return SXCValue.VBool(state.downScroll);
        });

        register(interpreter, "isMiddleScroll", 0, 0, function(args)
        {
            return SXCValue.VBool(state.middleScroll);
        });

        // -----------------------------------------
        // CHARACTER
        // -----------------------------------------

        register(interpreter, "playAnim", 2, 2, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
                char.playAnim(string(args[1]), true);

            return SXCValue.VNull;
        });

        register(interpreter, "danceCharacter", 1, 1, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
                char.dance();

            return SXCValue.VNull;
        });

        register(interpreter, "getCharacterX", 1, 1, function(args)
        {
            var char = character(state, string(args[0]));

            return SXCValue.VNumber(char == null ? 0 : char.x);
        });

        register(interpreter, "getCharacterY", 1, 1, function(args)
        {
            var char = character(state, string(args[0]));

            return SXCValue.VNumber(char == null ? 0 : char.y);
        });

        register(interpreter, "setCharacterPosition", 3, 3, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
            {
                char.x = number(args[1]);
                char.y = number(args[2]);
            }

            return SXCValue.VNull;
        });

        register(interpreter, "setCharacterX", 2, 2, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
                char.x = number(args[1]);

            return SXCValue.VNull;
        });

        register(interpreter, "setCharacterY", 2, 2, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
                char.y = number(args[1]);

            return SXCValue.VNull;
        });

        register(interpreter, "setCharacterVisible", 2, 2, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
                char.visible = bool(args[1]);

            return SXCValue.VNull;
        });

        register(interpreter, "setCharacterAlpha", 2, 2, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
                char.alpha = number(args[1]);

            return SXCValue.VNull;
        });

        register(interpreter, "setCharacterScale", 3, 3, function(args)
        {
            var char = character(state, string(args[0]));

            if (char != null)
            {
                char.setGraphicSize(
                    Std.int(char.frameWidth * number(args[1])),
                    Std.int(char.frameHeight * number(args[2]))
                );
            }

            return SXCValue.VNull;
        });

        register(interpreter, "getCharacterName", 1, 1, function(args)
        {
            var char = character(state, string(args[0]));

            return SXCValue.VString(
                char == null ? "" : char.curCharacter
            );
        });

        // -----------------------------------------
        // CAMERA
        // -----------------------------------------

        register(interpreter, "setCameraZoom", 2, 2, function(args)
        {
            var cam = camera(state, string(args[0]));

            if (cam != null)
                cam.zoom = number(args[1]);

            return SXCValue.VNull;
        });

        register(interpreter, "getCameraZoom", 1, 1, function(args)
        {
            var cam = camera(state, string(args[0]));

            return SXCValue.VNumber(cam == null ? 0 : cam.zoom);
        });

        register(interpreter, "setCameraPosition", 3, 3, function(args)
        {
            var cam = camera(state, string(args[0]));

            if (cam != null)
            {
                cam.scroll.x = number(args[1]);
                cam.scroll.y = number(args[2]);
            }

            return SXCValue.VNull;
        });

        register(interpreter, "setCameraAlpha", 2, 2, function(args)
        {
            var cam = camera(state, string(args[0]));

            if (cam != null)
                cam.alpha = number(args[1]);

            return SXCValue.VNull;
        });

        register(interpreter, "setCameraVisible", 2, 2, function(args)
        {
            var cam = camera(state, string(args[0]));

            if (cam != null)
                cam.visible = bool(args[1]);

            return SXCValue.VNull;
        });

        register(interpreter, "setCameraEnabled", 1, 1, function(args)
        {
            state.cameraEnabled = bool(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setCameraLerp", 1, 1, function(args)
        {
            state.cameraLerp = number(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setCameraBeatEnabled", 1, 1, function(args)
        {
            state.cameraBeatEnabled = bool(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setCameraBeatZoom", 1, 1, function(args)
        {
            state.cameraBeatZoom = number(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setHUDBeatZoom", 1, 1, function(args)
        {
            state.hudBeatZoom = number(args[0]);
            return SXCValue.VNull;
        });

        // -----------------------------------------
        // NOTES
        // -----------------------------------------

        register(interpreter, "getNoteCount", 0, 0, function(args)
        {
            return SXCValue.VNumber(
                state.notes == null ? 0 : state.notes.members.length
            );
        });

        register(interpreter, "getUnspawnNoteCount", 0, 0, function(args)
        {
            return SXCValue.VNumber(state.unspawnNotes.length);
        });

        register(interpreter, "getNoteX", 1, 1, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            return SXCValue.VNumber(note == null ? 0 : note.x);
        });

        register(interpreter, "getNoteY", 1, 1, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            return SXCValue.VNumber(note == null ? 0 : note.y);
        });

        register(interpreter, "getNoteTime", 1, 1, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            return SXCValue.VNumber(note == null ? 0 : note.strumTime);
        });

        register(interpreter, "getNoteLane", 1, 1, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            return SXCValue.VNumber(note == null ? -1 : note.noteData);
        });

        register(interpreter, "getNoteMustPress", 1, 1, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            return SXCValue.VBool(note != null && note.mustPress);
        });

        register(interpreter, "getNoteIsSustain", 1, 1, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            return SXCValue.VBool(note != null && note.isSustainNote);
        });

        register(interpreter, "setNotePosition", 3, 3, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            if (note != null)
            {
                note.x = number(args[1]);
                note.y = number(args[2]);
            }

            return SXCValue.VNull;
        });

        register(interpreter, "setNoteAlpha", 2, 2, function(args)
        {
            var note = getNote(state, Std.int(number(args[0])));

            if (note != null)
                note.alpha = number(args[1]);

            return SXCValue.VNull;
        });

        // -----------------------------------------
        // RECEPTORS
        // -----------------------------------------

        register(interpreter, "getReceptorX", 2, 2, function(args)
        {
            var player = bool(args[0]);
            var lane = Std.int(number(args[1]));
            var group = player ? state.playerStrums : state.opponentStrums;

            if (group == null || lane < 0 || lane >= group.members.length)
                return SXCValue.VNumber(0);

            return SXCValue.VNumber(group.members[lane].x);
        });

        register(interpreter, "getReceptorY", 2, 2, function(args)
        {
            var player = bool(args[0]);
            var lane = Std.int(number(args[1]));
            var group = player ? state.playerStrums : state.opponentStrums;

            if (group == null || lane < 0 || lane >= group.members.length)
                return SXCValue.VNumber(0);

            return SXCValue.VNumber(group.members[lane].y);
        });

        register(interpreter, "setReceptorPosition", 4, 4, function(args)
        {
            var player = bool(args[0]);
            var lane = Std.int(number(args[1]));
            var group = player ? state.playerStrums : state.opponentStrums;

            if (group != null && lane >= 0 && lane < group.members.length)
            {
                group.members[lane].x = number(args[2]);
                group.members[lane].y = number(args[3]);
            }

            return SXCValue.VNull;
        });

        // -----------------------------------------
        // STAGE
        // -----------------------------------------

        register(interpreter, "getStageCameraZoom", 0, 0, function(args)
        {
            return SXCValue.VNumber(
                state.stageManager == null ? 0 : state.stageManager.cameraZoom
            );
        });

        register(interpreter, "setStageCameraZoom", 1, 1, function(args)
        {
            if (state.stageManager != null)
            {
                state.stageManager.cameraZoom = number(args[0]);
                state.defaultCamZoom = number(args[0]);
                state.camGame.zoom = number(args[0]);
            }

            return SXCValue.VNull;
        });

        register(interpreter, "setStageCharacterPosition", 3, 3, function(args)
        {
            if (state.stageManager == null)
                return SXCValue.VNull;

            var name = string(args[0]).toLowerCase();
            var x = number(args[1]);
            var y = number(args[2]);

            var position = switch (name)
            {
                case "bf", "boyfriend", "player":
                    state.stageManager.boyfriendPosition;

                case "dad", "opponent":
                    state.stageManager.opponentPosition;

                case "gf", "girlfriend":
                    state.stageManager.girlfriendPosition;

                default:
                    null;
            };

            if (position != null)
            {
                position.x = x;
                position.y = y;
            }

            return SXCValue.VNull;
        });

        // -----------------------------------------
        // GAMEPLAY CONTROL
        // -----------------------------------------

        register(interpreter, "setDownScroll", 1, 1, function(args)
        {
            state.downScroll = bool(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setMiddleScroll", 1, 1, function(args)
        {
            state.middleScroll = bool(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setScrollSpeed", 1, 1, function(args)
        {
            state.scrollSpeed = number(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setSpawnTime", 1, 1, function(args)
        {
            state.spawnTime = number(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setReceptorY", 1, 1, function(args)
        {
            state.receptorY = number(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setCPUControlled", 1, 1, function(args)
        {
            state.cpuControlled = bool(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "setPracticeMode", 1, 1, function(args)
        {
            state.practiceMode = bool(args[0]);
            return SXCValue.VNull;
        });

        register(interpreter, "printGameState", 0, 0, function(args)
        {
            trace(
                "SXC GAME | Song: " +
                (PlayState.SONG == null ? "none" : PlayState.SONG.song) +
                " | Health: " + state.health +
                " | Score: " + state.songScore +
                " | Combo: " + state.combo +
                " | Misses: " + state.songMisses
            );

            return SXCValue.VNull;
        });
    }
}

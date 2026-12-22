
package;

import haxe.Json;
import Song.SwagSong;
import Song.SaxeNote;
import Song.SaxeBPMChange;

import EventParser.SaxeEvent;
import EventParser.SaxeEventData;

class SaxeJSONReader
{
    public var source:String;
    public var position:Int = 0;
    public var length:Int;

    public function new(source:String)
    {
        this.source = source;
        this.length = source.length;
    }

    public function skipWhitespace():Void
    {
        while (position < length)
        {
            var c = source.charCodeAt(position);

            if (c == 32 || c == 9 || c == 10 || c == 13)
                position++;
            else
                break;
        }
    }

    public function expect(char:String):Void
    {
        skipWhitespace();

        if (position >= length || source.charAt(position) != char)
            throw "Saxe JSON: expected '" + char + "' at position " + position;

        position++;
    }

    public function readString():String
    {
        skipWhitespace();

        if (position >= length || source.charAt(position) != '"')
            throw "Saxe JSON: expected string at position " + position;

        var start = position;
        position++;

        while (position < length)
        {
            var c = source.charCodeAt(position);

            if (c == 92)
            {
                position += 2;
                continue;
            }

            if (c == 34)
            {
                position++;
                return cast Json.parse(source.substring(start, position));
            }

            position++;
        }

        throw "Saxe JSON: unterminated string.";
    }

    public function readRawValue():String
    {
        skipWhitespace();

        if (position >= length)
            throw "Saxe JSON: unexpected end of input.";

        var start = position;
        var first = source.charAt(position);

        if (first == '"')
        {
            position++;

            while (position < length)
            {
                var c = source.charCodeAt(position);

                if (c == 92)
                {
                    position += 2;
                    continue;
                }

                if (c == 34)
                {
                    position++;
                    return source.substring(start, position);
                }

                position++;
            }

            throw "Saxe JSON: unterminated string.";
        }

        if (first == '{' || first == '[')
        {
            var depth = 0;
            var inString = false;

            while (position < length)
            {
                var c = source.charCodeAt(position);

                if (inString)
                {
                    if (c == 92)
                    {
                        position += 2;
                        continue;
                    }

                    if (c == 34)
                        inString = false;

                    position++;
                    continue;
                }

                if (c == 34)
                {
                    inString = true;
                    position++;
                    continue;
                }

                if (c == 123 || c == 91)
                    depth++;

                if (c == 125 || c == 93)
                {
                    depth--;

                    if (depth == 0)
                    {
                        position++;
                        return source.substring(start, position);
                    }
                }

                position++;
            }

            throw "Saxe JSON: incomplete object or array.";
        }

        while (position < length)
        {
            var c = source.charCodeAt(position);

            if (c == 32 || c == 9 || c == 10 || c == 13 ||
                c == 44 || c == 125 || c == 93)
                break;

            position++;
        }

        if (position == start)
            throw "Saxe JSON: invalid value at position " + position;

        return source.substring(start, position);
    }

    public function readValue():Dynamic
    {
        return Json.parse(readRawValue());
    }

    public function hasMore():Bool
    {
        skipWhitespace();
        return position < length;
    }
}

class ChartParser
{
    static function field(data:Dynamic, key:String):Dynamic
    {
        return data == null ? null : Reflect.field(data, key);
    }

    static function getString(
        data:Dynamic,
        key:String,
        fallback:String
    ):String
    {
        var value:Dynamic = field(data, key);

        if (value == null)
            return fallback;

        if (Std.isOfType(value, String))
            return cast value;

        return Std.string(value);
    }

    static function getFloat(
        data:Dynamic,
        key:String,
        fallback:Float
    ):Float
    {
        var value:Dynamic = field(data, key);

        if (value == null)
            return fallback;

        var result:Float;

        if (Std.isOfType(value, Int) || Std.isOfType(value, Float))
        {
            result = value;
        }
        else if (Std.isOfType(value, String))
        {
            result = Std.parseFloat(cast value);
        }
        else
        {
            return fallback;
        }

        return Math.isFinite(result) ? result : fallback;
    }

    static function getInt(
        data:Dynamic,
        key:String,
        fallback:Int
    ):Int
    {
        var value:Dynamic = field(data, key);

        if (value == null)
            return fallback;

        if (Std.isOfType(value, Int))
            return cast value;

        if (Std.isOfType(value, Float))
        {
            var number:Float = value;

            if (!Math.isFinite(number))
                return fallback;

            return Std.int(number);
        }

        if (Std.isOfType(value, String))
        {
            var parsed = Std.parseInt(cast value);
            return parsed == null ? fallback : parsed;
        }

        return fallback;
    }

    static function getBool(
        data:Dynamic,
        key:String,
        fallback:Bool
    ):Bool
    {
        var value:Dynamic = field(data, key);

        if (value == null)
            return fallback;

        return Std.isOfType(value, Bool) ? cast value : fallback;
    }

    private static function readEvents(
        reader:SaxeJSONReader
    ):Array<Dynamic>
    {
        var rawEvents:Dynamic = reader.readValue();

        if (rawEvents == null)
            return [];

        if (!Std.isOfType(rawEvents, Array))
            throw "Saxe Chart: events must be an array.";

        var parsed:Array<SaxeEvent> = EventParser.parse({
            events: rawEvents
        });

        var result:Array<Dynamic> = [];

        for (event in parsed)
        {
            result.push({
                time: event.time,
                events: event.events
            });
        }

        return result;
    }

    static function sortNotesIfNeeded(notes:Array<SaxeNote>):Void
    {
        var length = notes.length;

        if (length < 2)
            return;

        for (i in 1...length)
        {
            if (notes[i].time < notes[i - 1].time)
            {
                notes.sort(function(a:SaxeNote, b:SaxeNote):Int
                {
                    if (a.time < b.time) return -1;
                    if (a.time > b.time) return 1;
                    return 0;
                });

                return;
            }
        }
    }

    static function sortBPMChangesIfNeeded(
        changes:Array<SaxeBPMChange>
    ):Void
    {
        var length = changes.length;

        if (length < 2)
            return;

        for (i in 1...length)
        {
            if (changes[i].time < changes[i - 1].time)
            {
                changes.sort(function(a:SaxeBPMChange, b:SaxeBPMChange):Int
                {
                    if (a.time < b.time) return -1;
                    if (a.time > b.time) return 1;
                    return 0;
                });

                return;
            }
        }
    }

    static function readNotes(reader:SaxeJSONReader):Array<SaxeNote>
    {
        var result:Array<SaxeNote> = [];

        reader.expect("[");

        reader.skipWhitespace();

        if (reader.position < reader.length &&
            reader.source.charAt(reader.position) == "]")
        {
            reader.position++;
            return result;
        }

        while (true)
        {
            var raw:Dynamic = reader.readValue();

            if (raw != null)
            {
                var lane = getInt(raw, "lane", 0);
                var time = getFloat(raw, "time", 0);
                var sustain = getFloat(raw, "sustain", 0);

                if (lane < 0 || lane > 3)
                    throw "Saxe Chart: invalid lane: " + lane;

                if (time < 0 || sustain < 0)
                    throw "Saxe Chart: invalid time or duration.";

                result.push({
                    time: time,
                    lane: lane,
                    mustPress: getBool(raw, "mustPress", true),
                    sustain: sustain,
                    type: getString(raw, "type", "normal")
                });
            }

            reader.skipWhitespace();

            if (reader.position >= reader.length)
                throw "Saxe JSON: unexpected end of notes array.";

            var separator = reader.source.charAt(reader.position);
            reader.position++;

            if (separator == "]")
                break;

            if (separator != ",")
                throw "Saxe JSON: expected comma in notes array.";
        }

        return result;
    }

    static function readBPMChanges(
        reader:SaxeJSONReader,
        defaultBpm:Float
    ):Array<SaxeBPMChange>
    {
        var result:Array<SaxeBPMChange> = [];

        reader.expect("[");

        reader.skipWhitespace();

        if (reader.position < reader.length &&
            reader.source.charAt(reader.position) == "]")
        {
            reader.position++;
            return result;
        }

        while (true)
        {
            var raw:Dynamic = reader.readValue();

            if (raw != null)
            {
                var changeTime = getFloat(raw, "time", 0);
                var changeBpm = getFloat(raw, "bpm", defaultBpm);

                if (changeBpm <= 0 || changeTime < 0)
                    throw "Saxe Chart: invalid BPM change.";

                result.push({
                    time: changeTime,
                    bpm: changeBpm
                });
            }

            reader.skipWhitespace();

            if (reader.position >= reader.length)
                throw "Saxe JSON: unexpected end of BPM changes array.";

            var separator = reader.source.charAt(reader.position);
            reader.position++;

            if (separator == "]")
                break;

            if (separator != ",")
                throw "Saxe JSON: expected comma in BPM changes array.";
        }

        return result;
    }

    public static function parse(rawJson:String):SwagSong
    {
        if (rawJson == null || rawJson.length == 0)
            throw "Saxe Chart: empty chart data.";

        var reader = new SaxeJSONReader(rawJson);

        var bpm:Float = 100;
        var version:Int = 1;
        var song:String = "Unknown";
        var speed:Float = 1;
        var needsVoices:Bool = true;
        var player1:String = "bf";
        var player2:String = "dad";
        var gfVersion:String = "gf";
        var stage:String = "stage";

        var notes:Array<SaxeNote> = [];
        var bpmChanges:Array<SaxeBPMChange> = [];
        var events:Array<Dynamic> = [];

        try
        {
            reader.expect("{");

            while (true)
            {
                reader.skipWhitespace();

                if (reader.position >= reader.length)
                    throw "Saxe JSON: incomplete root object.";

                if (reader.source.charAt(reader.position) == "}")
                {
                    reader.position++;
                    break;
                }

                var key = reader.readString();

                reader.expect(":");

                switch (key)
                {
                    case "notes":
                        notes = readNotes(reader);

                    case "bpmChanges":
                        bpmChanges = readBPMChanges(reader, bpm);

                    case "events":
                        events = readEvents(reader);

                    case "bpm":
                        bpm = getFloat(
                            {value: reader.readValue()},
                            "value",
                            100
                        );

                    case "version":
                        version = getInt(
                            {value: reader.readValue()},
                            "value",
                            1
                        );

                    case "song":
                        song = getString(
                            {value: reader.readValue()},
                            "value",
                            "Unknown"
                        );

                    case "speed":
                        speed = getFloat(
                            {value: reader.readValue()},
                            "value",
                            1
                        );

                    case "needsVoices":
                        needsVoices = getBool(
                            {value: reader.readValue()},
                            "value",
                            true
                        );

                    case "player1":
                        player1 = getString(
                            {value: reader.readValue()},
                            "value",
                            "bf"
                        );

                    case "player2":
                        player2 = getString(
                            {value: reader.readValue()},
                            "value",
                            "dad"
                        );

                    case "gfVersion":
                        gfVersion = getString(
                            {value: reader.readValue()},
                            "value",
                            "gf"
                        );

                    case "stage":
                        stage = getString(
                            {value: reader.readValue()},
                            "value",
                            "stage"
                        );

                    default:
                        reader.readRawValue();
                }

                reader.skipWhitespace();

                if (reader.position >= reader.length)
                    throw "Saxe JSON: incomplete root object.";

                var separator = reader.source.charAt(reader.position);
                reader.position++;

                if (separator == "}")
                    break;

                if (separator != ",")
                    throw "Saxe JSON: expected comma in root object.";
            }

            if (reader.hasMore())
                throw "Saxe JSON: unexpected data after root object.";
        }
        catch (e:Dynamic)
        {
            throw "Saxe Chart: invalid json: " + Std.string(e);
        }

        if (!Math.isFinite(bpm) || bpm <= 0)
            throw "Saxe Chart: BPM needs to be greater than zero.";

        sortNotesIfNeeded(notes);
        sortBPMChangesIfNeeded(bpmChanges);

        return {
            version: version,
            song: song,
            bpm: bpm,
            speed: speed,
            needsVoices: needsVoices,
            player1: player1,
            player2: player2,
            gfVersion: gfVersion,
            stage: stage,
            notes: notes,
            bpmChanges: bpmChanges,
            events: events
        };
    }
}

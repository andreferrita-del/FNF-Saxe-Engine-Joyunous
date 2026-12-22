
package backend;

using StringTools;

import openfl.utils.Assets;

class SaxeWeek
{
    public var id:String;
    public var fileName:String;
    public var weekName:String;
    public var storyName:String;
    public var weekBackground:String;

    public var weekCharacters:Array<String>;
    public var difficulties:Array<String>;
    public var defaultDifficulty:String;

    public var songs:Array<SaxeWeekSong>;

    public var startUnlocked:Bool;
    public var unlockAfter:String;

    public var storyMode:Bool;
    public var freeplay:Bool;

    public function new()
    {
        id = "";
        fileName = "";
        weekName = "";
        storyName = "";
        weekBackground = "";

        weekCharacters = ["bf", "dad", "gf"];
        difficulties = ["Easy", "Normal", "Hard"];
        defaultDifficulty = "Normal";

        songs = [];

        startUnlocked = true;
        unlockAfter = null;

        storyMode = true;
        freeplay = true;
    }

    public static function loadAll():Array<SaxeWeek>
    {
        var result:Array<SaxeWeek> = [];
        var weekFiles:Array<String> = [];

        // Get all registered OpenFL assets.
        var assets:Array<String> = Assets.list();

        // Find every JSON file inside the weeks directory.
        for (asset in assets)
        {
            var path:String = asset.replace("\\", "/");

            if (!path.startsWith("assets/data/weeks/"))
                continue;

            if (!path.toLowerCase().endsWith(".json"))
                continue;

            if (!weekFiles.contains(path))
                weekFiles.push(path);
        }

        // Load each JSON file as an independent Week.
        for (path in weekFiles)
        {
            try
            {
                if (!Assets.exists(path))
                    continue;

                var content:String = Assets.getText(path);

                if (content == null || content.trim() == "")
                    continue;

                var json:Dynamic = haxe.Json.parse(content);

                if (json == null)
                    continue;

                var week:SaxeWeek = fromJson(json);

                week.fileName = path.substring(
                    "assets/data/weeks/".length,
                    path.length - 5
                );

                if (week.id == "")
                    week.id = week.fileName;

                if (week.weekName == "")
                    week.weekName = week.fileName;

                if (week.storyName == "")
                    week.storyName = week.weekName;

                result.push(week);

                trace("Saxe: Week loaded: " + week.id);
            }
            catch (e:Dynamic)
            {
                trace(
                    "Saxe: error loading Week " +
                    path + ": " + e
                );
            }
        }

        // Sort all Weeks by filename.
        result.sort(function(a:SaxeWeek, b:SaxeWeek):Int
        {
            return Reflect.compare(a.fileName, b.fileName);
        });

        trace(
            "Saxe: " + result.length +
            " weeks loaded."
        );

        return result;
    }

    public static function fromJson(data:Dynamic):SaxeWeek
    {
        var week:SaxeWeek = new SaxeWeek();

        if (data == null)
            return week;

        // ID
        if (Reflect.hasField(data, "id") && data.id != null)
            week.id = Std.string(data.id);

        // Week name
        if (Reflect.hasField(data, "name") && data.name != null)
            week.weekName = Std.string(data.name);
        else if (Reflect.hasField(data, "weekName") && data.weekName != null)
            week.weekName = Std.string(data.weekName);

        // Story name
        if (Reflect.hasField(data, "storyName") && data.storyName != null)
            week.storyName = Std.string(data.storyName);

        // Week background
        if (Reflect.hasField(data, "weekBackground") && data.weekBackground != null)
            week.weekBackground = Std.string(data.weekBackground);

        // Unlock requirements
        if (Reflect.hasField(data, "unlockAfter"))
        {
            if (data.unlockAfter == null)
                week.unlockAfter = null;
            else
                week.unlockAfter = Std.string(data.unlockAfter);

            week.startUnlocked = data.unlockAfter == null;
        }

        if (Reflect.hasField(data, "startUnlocked"))
            week.startUnlocked = data.startUnlocked == true;

        // Characters
        if (Reflect.hasField(data, "characters") && data.characters != null)
        {
            var characters:Dynamic = data.characters;

            week.weekCharacters = [];

            if (Reflect.hasField(characters, "player") && characters.player != null)
                week.weekCharacters.push(Std.string(characters.player));
            else
                week.weekCharacters.push("bf");

            if (Reflect.hasField(characters, "opponent") && characters.opponent != null)
                week.weekCharacters.push(Std.string(characters.opponent));
            else
                week.weekCharacters.push("dad");

            if (Reflect.hasField(characters, "girlfriend") && characters.girlfriend != null)
                week.weekCharacters.push(Std.string(characters.girlfriend));
            else
                week.weekCharacters.push("gf");
        }
        else if (
            Reflect.hasField(data, "weekCharacters") &&
            Std.isOfType(data.weekCharacters, Array)
        )
        {
            week.weekCharacters = [];

            for (character in (cast data.weekCharacters:Array<Dynamic>))
            {
                if (character != null)
                    week.weekCharacters.push(Std.string(character));
            }
        }

        // Difficulties
        if (Reflect.hasField(data, "difficulties") && data.difficulties != null)
        {
            week.difficulties = [];

            if (Std.isOfType(data.difficulties, Array))
            {
                for (difficulty in (cast data.difficulties:Array<Dynamic>))
                {
                    if (difficulty == null)
                        continue;

                    var value:String = StringTools.trim(Std.string(difficulty));

                    if (value != "")
                        week.difficulties.push(value);
                }
            }
            else
            {
                var diffString:String = Std.string(data.difficulties);

                for (difficulty in diffString.split(","))
                {
                    var value:String = StringTools.trim(difficulty);

                    if (value != "")
                        week.difficulties.push(value);
                }
            }
        }

        // Default difficulty
        if (
            Reflect.hasField(data, "defaultDifficulty") &&
            data.defaultDifficulty != null
        )
        {
            week.defaultDifficulty = Std.string(data.defaultDifficulty);
        }

        // Story Mode
        if (Reflect.hasField(data, "storyMode"))
            week.storyMode = data.storyMode == true;

        // Freeplay
        if (Reflect.hasField(data, "freeplay"))
            week.freeplay = data.freeplay == true;

        // Songs
        if (
            Reflect.hasField(data, "songs") &&
            Std.isOfType(data.songs, Array)
        )
        {
            for (songData in (cast data.songs:Array<Dynamic>))
            {
                if (songData == null)
                    continue;

                var song:SaxeWeekSong = new SaxeWeekSong();

                // Legacy format: ["song", "character", color]
                if (Std.isOfType(songData, Array))
                {
                    var values:Array<Dynamic> = cast songData;

                    if (values.length > 0 && values[0] != null)
                        song.name = Std.string(values[0]);

                    if (values.length > 1 && values[1] != null)
                        song.character = Std.string(values[1]);

                    if (values.length > 2 && values[2] != null)
                        song.color = parseColor(values[2]);
                }
                // Official format: {name, character, color}
                else
                {
                    if (Reflect.hasField(songData, "name") && songData.name != null)
                        song.name = Std.string(songData.name);

                    if (Reflect.hasField(songData, "character") && songData.character != null)
                        song.character = Std.string(songData.character);

                    if (Reflect.hasField(songData, "color") && songData.color != null)
                        song.color = parseColor(songData.color);
                }

                if (song.name != "")
                    week.songs.push(song);
            }
        }

        return week;
    }

    static function parseColor(value:Dynamic):Int
    {
        if (value == null)
            return -7179779;

        if (Std.isOfType(value, String))
        {
            var color:String = Std.string(value).trim();

            if (color.startsWith("#"))
                color = color.substr(1);

            if (color.startsWith("0x") || color.startsWith("0X"))
                color = color.substr(2);

            var parsed:Null<Int> = Std.parseInt("0x" + color);

            if (parsed != null)
                return parsed;
        }

        return Std.int(value);
    }
}

class SaxeWeekSong
{
    public var name:String = "";
    public var character:String = "";
    public var color:Int = -7179779;

    public function new()
    {
    }
}


package;

import lime.utils.Assets;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

using StringTools;

typedef SaxeNote =
{
    var time:Float;
    var lane:Int;
    var mustPress:Bool;
    var sustain:Float;
    var type:String;
}

typedef SaxeBPMChange =
{
    var time:Float;
    var bpm:Float;
}

typedef SwagSong =
{
    var version:Int;
    var song:String;
    var bpm:Float;
    var speed:Float;
    var needsVoices:Bool;
    var player1:String;
    var player2:String;
    var gfVersion:String;
    var stage:String;
    var notes:Array<SaxeNote>;
    var bpmChanges:Array<SaxeBPMChange>;
    var events:Array<Dynamic>;
}

class Song
{
    public static function loadFromJson(songName:String):SwagSong
    {
        var path = "assets/data/charts/" + formatToSongPath(songName) + ".json";
        var rawJson:String;

        #if sys
        if (FileSystem.exists(path))
            rawJson = File.getContent(path);
        else
            rawJson = Assets.getText(path);
        #else
        rawJson = Assets.getText(path);
        #end

        return ChartParser.parse(rawJson);
    }

    public static function parseJSON(rawJson:String):SwagSong
    {
        return ChartParser.parse(rawJson);
    }

    public static function formatToSongPath(value:String):String
    {
        return value.toLowerCase().trim().replace(" ", "-");
    }
}


package;

import haxe.Json;
import openfl.utils.Assets;

#if sys
import sys.FileSystem;
import sys.io.File;
#end

typedef SaxeEventData =
{
    var name:String;
    var value1:String;
    var value2:String;
}

typedef SaxeEvent =
{
    var time:Float;
    var events:Array<SaxeEventData>;
}

class EventParser
{
    public static function load(songName:String):Array<SaxeEvent>
    {
        if (songName == null || songName.length == 0)
            return [];

        var formattedName = Song.formatToSongPath(songName);
        var path = "assets/data/events/" + formattedName + "-events.json";

        try
        {
            var content:String = null;

            if (Assets.exists(path))
                content = Assets.getText(path);

            #if sys
            else if (FileSystem.exists(path) && !FileSystem.isDirectory(path))
                content = File.getContent(path);
            #end

            if (content == null)
            {
                trace("EventParser: Events file not found: " + path);
                return [];
            }

            return parseJSON(content);
        }
        catch (e:Dynamic)
        {
            trace("EventParser Error: " + Std.string(e));
            return [];
        }
    }

    public static function parseJSON(json:String):Array<SaxeEvent>
    {
        try
        {
            return parse(Json.parse(json));
        }
        catch (e:Dynamic)
        {
            trace("EventParser JSON Error: " + Std.string(e));
            return [];
        }
    }

    public static function parse(data:Dynamic):Array<SaxeEvent>
    {
        var result:Array<SaxeEvent> = [];

        if (data == null)
            return result;

        var songData:Dynamic = Reflect.field(data, "song");

        if (songData == null)
            songData = data;

        var eventData:Dynamic = Reflect.field(songData, "events");

        if (eventData == null || !Std.isOfType(eventData, Array))
            return result;

        var entries:Array<Dynamic> = cast eventData;

        for (entry in entries)
        {
            if (!Std.isOfType(entry, Array))
                continue;

            var values:Array<Dynamic> = cast entry;

            if (values.length < 2)
                continue;

            var time:Float = Std.parseFloat(Std.string(values[0]));

            if (!Math.isFinite(time) || time < 0)
                continue;

            if (!Std.isOfType(values[1], Array))
                continue;

            var eventList:Array<Dynamic> = cast values[1];
            var parsedEvents:Array<SaxeEventData> = [];

            for (event in eventList)
            {
                if (!Std.isOfType(event, Array))
                    continue;

                var args:Array<Dynamic> = cast event;

                if (args.length == 0 || args[0] == null)
                    continue;

                parsedEvents.push({
                    name: Std.string(args[0]),
                    value1: args.length > 1 && args[1] != null
                        ? Std.string(args[1]) : "",
                    value2: args.length > 2 && args[2] != null
                        ? Std.string(args[2]) : ""
                });
            }

            if (parsedEvents.length == 0)
                continue;

            result.push({
                time: time,
                events: parsedEvents
            });
        }

        result.sort(function(a:SaxeEvent, b:SaxeEvent):Int
        {
            return a.time < b.time ? -1 : (a.time > b.time ? 1 : 0);
        });

        return result;
    }
}

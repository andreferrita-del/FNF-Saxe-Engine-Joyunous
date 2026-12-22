
package;

import lime.utils.Assets;
import haxe.io.Bytes;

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

class SaxeNoteStore
{
    static inline var BLOCK_SIZE:Int = 65536;
    static inline var RECORD_SIZE:Int = 20;

    private var blocks:Array<Bytes> = [];
    private var typeIds:Map<String, Int> = new Map();
    private var types:Array<String> = [];
    private var count:Int = 0;

    public var length(get, never):Int;

    inline function get_length():Int
    {
        return count;
    }

    public function new()
    {
    }

    public function push(
        time:Float,
        lane:Int,
        mustPress:Bool,
        sustain:Float,
        type:String
    ):Void
    {
        if (type == null)
            type = "normal";

        var typeId = typeIds.get(type);

        if (typeId == null)
        {
            typeId = types.length;

            if (typeId > 65535)
                throw "Saxe Chart: too many distinct note types.";

            typeIds.set(type, typeId);
            types.push(type);
        }

        var blockIndex = Std.int(count / BLOCK_SIZE);
        var noteIndex = count % BLOCK_SIZE;

        if (blockIndex == blocks.length)
            blocks.push(Bytes.alloc(BLOCK_SIZE * RECORD_SIZE));

        var bytes = blocks[blockIndex];
        var offset = noteIndex * RECORD_SIZE;

        bytes.setDouble(offset, time);
        bytes.setDouble(offset + 8, sustain);
        bytes.set(offset + 16, lane);
        bytes.set(offset + 17, mustPress ? 1 : 0);
        bytes.setUInt16(offset + 18, typeId);

        count++;
    }

    @:arrayAccess
    public inline function get(index:Int):SaxeNote
    {
        if (index < 0 || index >= count)
            throw "Saxe Chart: note index out of range.";

        var blockIndex = Std.int(index / BLOCK_SIZE);
        var offset = (index % BLOCK_SIZE) * RECORD_SIZE;
        var bytes = blocks[blockIndex];

        return {
            time: bytes.getDouble(offset),
            sustain: bytes.getDouble(offset + 8),
            lane: bytes.get(offset + 16),
            mustPress: bytes.get(offset + 17) != 0,
            type: types[bytes.getUInt16(offset + 18)]
        };
    }

    public inline function timeAt(index:Int):Float
    {
        var blockIndex = Std.int(index / BLOCK_SIZE);
        var offset = (index % BLOCK_SIZE) * RECORD_SIZE;
        return blocks[blockIndex].getDouble(offset);
    }

    public inline function laneAt(index:Int):Int
    {
        var blockIndex = Std.int(index / BLOCK_SIZE);
        var offset = (index % BLOCK_SIZE) * RECORD_SIZE;
        return blocks[blockIndex].get(offset + 16);
    }

    public inline function mustPressAt(index:Int):Bool
    {
        var blockIndex = Std.int(index / BLOCK_SIZE);
        var offset = (index % BLOCK_SIZE) * RECORD_SIZE;
        return blocks[blockIndex].get(offset + 17) != 0;
    }

    public inline function sustainAt(index:Int):Float
    {
        var blockIndex = Std.int(index / BLOCK_SIZE);
        var offset = (index % BLOCK_SIZE) * RECORD_SIZE;
        return blocks[blockIndex].getDouble(offset + 8);
    }

    public inline function typeAt(index:Int):String
    {
        var blockIndex = Std.int(index / BLOCK_SIZE);
        var offset = (index % BLOCK_SIZE) * RECORD_SIZE;
        return types[blocks[blockIndex].getUInt16(offset + 18)];
    }

    public function sortByTime():Void
    {
        var start = Std.int(count / 2) - 1;

        while (start >= 0)
        {
            siftDown(start, count - 1);
            start--;
        }

        var end = count - 1;

        while (end > 0)
        {
            swap(0, end);
            end--;
            siftDown(0, end);
        }
    }

    function siftDown(root:Int, end:Int):Void
    {
        while (root * 2 + 1 <= end)
        {
            var child = root * 2 + 1;
            var swapIndex = root;

            if (timeAt(swapIndex) < timeAt(child))
                swapIndex = child;

            if (child + 1 <= end && timeAt(swapIndex) < timeAt(child + 1))
                swapIndex = child + 1;

            if (swapIndex == root)
                return;

            swap(root, swapIndex);
            root = swapIndex;
        }
    }

    function swap(first:Int, second:Int):Void
    {
        if (first == second)
            return;

        var firstBlock = Std.int(first / BLOCK_SIZE);
        var firstOffset = (first % BLOCK_SIZE) * RECORD_SIZE;
        var secondBlock = Std.int(second / BLOCK_SIZE);
        var secondOffset = (second % BLOCK_SIZE) * RECORD_SIZE;
        var firstBytes = blocks[firstBlock];
        var secondBytes = blocks[secondBlock];

        for (offset in 0...RECORD_SIZE)
        {
            var value = firstBytes.get(firstOffset + offset);
            firstBytes.set(firstOffset + offset, secondBytes.get(secondOffset + offset));
            secondBytes.set(secondOffset + offset, value);
        }
    }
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
    var notes:SaxeNoteStore;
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

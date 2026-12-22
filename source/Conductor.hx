
package;

import Song.SwagSong;
import Song.SaxeBPMChange;

typedef BPMChangeEvent =
{
    var stepTime:Int;
    var songTime:Float;
    var bpm:Float;
    var stepCrochet:Float;
}

class Conductor
{
    public static var bpm:Float = 100;
    public static var crochet:Float = 600;
    public static var stepCrochet:Float = 150;

    public static var songPosition:Float = 0;
    public static var lastSongPos:Float = 0;
    public static var offset:Float = 0;
    public static var safeZoneOffset:Float = 166.67;

    public static var bpmChangeMap:Array<BPMChangeEvent> = [];

    public function new()
    {
    }

    public static function calculateCrochet(value:Float):Float
    {
        return (60 / value) * 1000;
    }

    public static function changeBPM(newBpm:Float):Void
    {
        if (newBpm <= 0)
            return;

        bpm = newBpm;
        crochet = calculateCrochet(bpm);
        stepCrochet = crochet / 4;
    }

    public static function mapBPMChanges(song:SwagSong):Void
    {
        bpmChangeMap = [];

        var changes:Array<SaxeBPMChange> = song.bpmChanges.copy();

        changes.sort(function(a, b)
        {
            if (a.time < b.time) return -1;
            if (a.time > b.time) return 1;
            return 0;
        });

        var currentBpm:Float = song.bpm;
        var currentTime:Float = 0;
        var currentStep:Float = 0;

        bpmChangeMap.push({
            stepTime: 0,
            songTime: 0,
            bpm: currentBpm,
            stepCrochet: calculateCrochet(currentBpm) / 4
        });

        for (change in changes)
        {
            if (change.time <= currentTime)
            {
                if (change.time == 0)
                {
                    currentBpm = change.bpm;

                    bpmChangeMap[0] = {
                        stepTime: 0,
                        songTime: 0,
                        bpm: currentBpm,
                        stepCrochet: calculateCrochet(currentBpm) / 4
                    };
                }

                continue;
            }

            currentStep += (change.time - currentTime) /
                (calculateCrochet(currentBpm) / 4);

            currentTime = change.time;
            currentBpm = change.bpm;

            bpmChangeMap.push({
                stepTime: Math.round(currentStep),
                songTime: currentTime,
                bpm: currentBpm,
                stepCrochet: calculateCrochet(currentBpm) / 4
            });
        }

        changeBPM(song.bpm);
    }

    public static function getBPMFromSeconds(time:Float):BPMChangeEvent
    {
        var current:BPMChangeEvent = {
            stepTime: 0,
            songTime: 0,
            bpm: bpm,
            stepCrochet: calculateCrochet(bpm) / 4
        };

        for (change in bpmChangeMap)
        {
            if (time >= change.songTime)
                current = change;
            else
                break;
        }

        return current;
    }

    public static function getBPMFromStep(step:Float):BPMChangeEvent
    {
        var current:BPMChangeEvent = {
            stepTime: 0,
            songTime: 0,
            bpm: bpm,
            stepCrochet: calculateCrochet(bpm) / 4
        };

        for (change in bpmChangeMap)
        {
            if (step >= change.stepTime)
                current = change;
            else
                break;
        }

        return current;
    }

    public static function getStep(time:Float):Float
    {
        var change = getBPMFromSeconds(time);

        return change.stepTime +
            (time - change.songTime) / change.stepCrochet;
    }

    public static function getStepRounded(time:Float):Int
    {
        return Math.round(getStep(time));
    }

    public static function getBeat(time:Float):Float
    {
        return getStep(time) / 4;
    }

    public static function getBeatRounded(time:Float):Int
    {
        return Math.floor(getStep(time) / 4);
    }

    public static function beatToSeconds(beat:Float):Float
    {
        var step = beat * 4;
        var change = getBPMFromStep(step);

        return change.songTime +
            ((step - change.stepTime) * change.stepCrochet);
    }

    public static function judgeNote(diff:Float, ratings:Array<Rating>):Rating
    {
        for (rating in ratings)
        {
            if (Math.abs(diff) <= rating.hitWindow)
                return rating;
        }

        return ratings.length > 0 ? ratings[ratings.length - 1] : null;
    }
}

class Rating
{
    public var name:String;
    public var image:String;
    public var counter:String;
    public var hitWindow:Float;
    public var ratingMod:Float;
    public var score:Int;
    public var noteSplash:Bool;

    public function new(
        name:String,
        hitWindow:Float = 45,
        ratingMod:Float = 1,
        score:Int = 350,
        noteSplash:Bool = true
    )
    {
        this.name = name;
        this.image = name;
        this.counter = name + "s";
        this.hitWindow = hitWindow;
        this.ratingMod = ratingMod;
        this.score = score;
        this.noteSplash = noteSplash;
    }
}

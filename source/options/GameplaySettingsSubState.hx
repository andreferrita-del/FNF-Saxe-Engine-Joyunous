
package options;

import flixel.FlxG;

class GameplaySettingsSubState extends BaseOptionsMenu
{
    public function new()
    {
        var options:Array<Option> = [];

        options.push(new Option("Controller Mode", "Enables controller-oriented controls.", "controllerMode", "bool", false));
        options.push(new Option("Downscroll", "Notes move down instead of up.", "downScroll", "bool", false));
        options.push(new Option("Middlescroll", "Centers the player's notes.", "middleScroll", "bool", false));
        options.push(new Option("Opponent Notes", "Shows or hides opponent notes.", "opponentStrums", "bool", true));
        options.push(new Option("Ghost Tapping", "Prevents misses when pressing keys without hittable notes.", "ghostTapping", "bool", true));
        options.push(new Option("Disable Reset Button", "Disables the reset input during gameplay.", "noReset", "bool", false));

        var hitsound = new Option("Hitsound Volume", "Controls the volume of note hitsounds.", "hitsoundVolume", "percent", 0);
        hitsound.minValue = 0.0;
        hitsound.maxValue = 1.0;
        hitsound.changeValue = 0.1;
        hitsound.decimals = 1;
        hitsound.displayFormat = "%v%";
        hitsound.onChange = onChangeHitsoundVolume;
        options.push(hitsound);

        var rating = new Option("Rating Offset", "Changes the timing offset for note ratings.", "ratingOffset", "int", 0);
        rating.minValue = -30;
        rating.maxValue = 30;
        rating.changeValue = 1;
        rating.displayFormat = "%vms";
        options.push(rating);

        var sick = new Option("Sick Hit Window", "Changes the timing window for Sick ratings.", "sickWindow", "int", 45);
        sick.minValue = 15;
        sick.maxValue = 45;
        sick.changeValue = 1;
        sick.displayFormat = "%vms";
        options.push(sick);

        var good = new Option("Good Hit Window", "Changes the timing window for Good ratings.", "goodWindow", "int", 90);
        good.minValue = 15;
        good.maxValue = 90;
        good.changeValue = 1;
        good.displayFormat = "%vms";
        options.push(good);

        var bad = new Option("Bad Hit Window", "Changes the timing window for Bad ratings.", "badWindow", "int", 135);
        bad.minValue = 15;
        bad.maxValue = 135;
        bad.changeValue = 1;
        bad.displayFormat = "%vms";
        options.push(bad);

        var safe = new Option("Safe Frames", "Changes the allowed timing tolerance.", "safeFrames", "float", 10);
        safe.minValue = 2;
        safe.maxValue = 10;
        safe.changeValue = 0.1;
        safe.decimals = 1;
        options.push(safe);

        super("Gameplay Settings", options);
    }

    function onChangeHitsoundVolume():Void
    {
        var volume:Float = cast optionsArray[6].getValue();

        if (volume > 0)
            FlxG.sound.play("assets/sounds/hitsound.ogg", volume);
    }
}

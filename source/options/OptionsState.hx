
package options;

import states.MainMenuState;
import mobile.options.MobileOptionsSubState;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.FlxCamera;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import flixel.group.FlxGroup.FlxTypedGroup;

#if mobile
import ui.FlxVirtualPad;
import ui.FlxVirtualPad.FlxDPadMode;
import ui.FlxVirtualPad.FlxActionMode;
#end

class OptionsState extends FlxState
{
    var options:Array<String> = [
        "Controls",
        "Adjust Delay and Combo",
        "Graphics",
        "Visuals and UI",
        "Gameplay",
        "Mobile Options"
    ];

    var curSelected:Int = 0;

    var grpOptions:FlxTypedGroup<Alphabet>;

    var background:FlxSprite;
    var description:FlxText;

    #if mobile
    var mobilePad:FlxVirtualPad;
    var mobileCamera:FlxCamera;

    var lastUp:Bool = false;
    var lastDown:Bool = false;
    var lastAccept:Bool = false;
    var lastBack:Bool = false;
    #end

    override public function create():Void
    {
        super.create();

        background = new FlxSprite().loadGraphic(
            "assets/images/menu-ui/menuDesat.png"
        );

        background.color = 0xFF202020;
        background.setGraphicSize(FlxG.width, FlxG.height);
        background.updateHitbox();

        add(background);

        var title = new FlxText(
            0,
            35,
            FlxG.width,
            "OPTIONS",
            42
        );

        title.setFormat(
            null,
            42,
            FlxColor.WHITE,
            CENTER
        );

        add(title);

        grpOptions = new FlxTypedGroup<Alphabet>();
        add(grpOptions);

        for (i in 0...options.length)
        {
            var item = new Alphabet(
                0,
                130 + i * 75,
                options[i],
                true
            );

            item.isMenuItem = true;
            item.targetY = i;

            grpOptions.add(item);
        }

        description = new FlxText(
            40,
            FlxG.height - 75,
            FlxG.width - 80,
            "",
            18
        );

        description.setFormat(
            null,
            18,
            FlxColor.WHITE,
            CENTER
        );

        add(description);

        changeSelection(0);

        #if mobile
        createMobileControls();
        #end
    }

    #if mobile
    function createMobileControls():Void
    {
        mobileCamera = new FlxCamera();

        mobileCamera.bgColor = FlxColor.TRANSPARENT;

        FlxG.cameras.add(mobileCamera, false);

        FlxG.cameras.setDefaultDrawTarget(mobileCamera, false);

        mobilePad = new FlxVirtualPad(
            FlxDPadMode.UP_DOWN,
            FlxActionMode.A_B
        );

        var margin:Float = 24;

        mobilePad.dPad.scale.set(1, 1);
        mobilePad.dPad.updateHitbox();

        mobilePad.dPad.x = margin;

        mobilePad.dPad.y =
            FlxG.height - mobilePad.dPad.height - margin;

        mobilePad.buttonA.scale.set(1, 1);
        mobilePad.buttonA.updateHitbox();

        mobilePad.buttonA.x =
            FlxG.width - mobilePad.buttonA.width - margin;

        mobilePad.buttonA.y =
            FlxG.height - mobilePad.buttonA.height - margin;

        mobilePad.buttonB.scale.set(1, 1);
        mobilePad.buttonB.updateHitbox();

        mobilePad.buttonB.x = mobilePad.buttonA.x;

        mobilePad.buttonB.y =
            mobilePad.buttonA.y -
            mobilePad.buttonB.height - 15;

        mobilePad.cameras = [mobileCamera];

        mobilePad.scrollFactor.set(0, 0);

        add(mobilePad);
    }
    #end

    function changeSelection(change:Int):Void
    {
        curSelected += change;

        if (curSelected < 0)
            curSelected = options.length - 1;

        if (curSelected >= options.length)
            curSelected = 0;

        for (i in 0...grpOptions.length)
        {
            var item = grpOptions.members[i];

            if (item == null)
                continue;

            item.targetY = i - curSelected;

            item.alpha = i == curSelected ? 1 : 0.6;
        }

        description.text = switch (curSelected)
        {
            case 0: "Configure keyboard controls.";
            case 1: "Adjust note delay and combo offsets.";
            case 2: "Configure graphics settings.";
            case 3: "Customize visuals and interface.";
            case 4: "Configure gameplay settings.";
            case 5: "Configure mobile options.";
            default: "";
        };
    }

    function openSelected():Void
    {
        switch (curSelected)
        {
            case 0:
                openSubState(new ControlsSubState());

            case 1:
                FlxG.switchState(
                    () -> new NoteOffsetState()
                );

            case 2:
                openSubState(new GraphicsSettingsSubState());

            case 3:
                openSubState(new VisualsUISubState());

            case 4:
                openSubState(new GameplaySettingsSubState());

            case 5:
                openSubState(new MobileOptionsSubState());
        }
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        var up = FlxG.keys.justPressed.UP;
        var down = FlxG.keys.justPressed.DOWN;

        var accept =
            FlxG.keys.justPressed.ENTER ||
            FlxG.keys.justPressed.SPACE;

        var back =
            FlxG.keys.justPressed.ESCAPE ||
            FlxG.keys.justPressed.BACKSPACE;

        #if mobile
        var padUp = mobilePad.buttonUp.pressed;
        var padDown = mobilePad.buttonDown.pressed;

        var padAccept = mobilePad.buttonA.pressed;
        var padBack = mobilePad.buttonB.pressed;

        up = up || (padUp && !lastUp);
        down = down || (padDown && !lastDown);

        accept = accept || (padAccept && !lastAccept);
        back = back || (padBack && !lastBack);

        lastUp = padUp;
        lastDown = padDown;

        lastAccept = padAccept;
        lastBack = padBack;
        #end

        if (up)
            changeSelection(-1);

        if (down)
            changeSelection(1);

        if (accept)
            openSelected();

        if (back)
        {
            FlxG.switchState(
                () -> new MainMenuState()
            );
        }
    }

    override public function destroy():Void
    {
        #if mobile
        if (mobileCamera != null)
        {
            FlxG.cameras.remove(mobileCamera, true);
            mobileCamera = null;
        }
        #end

        super.destroy();
    }
}


package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;
import flixel.graphics.frames.FlxAtlasFrames;

import options.OptionsState;

class MainMenuState extends FlxState
{
    public static var curSelected:Int = 0;

    private var menuItems:FlxTypedGroup<FlxSprite>;

    private var options:Array<String> = [
        "story_mode",
        "freeplay",
        "donate",
        "options"
    ];

    private var selectedSomething:Bool = false;

    private var background:FlxSprite;
    private var magenta:FlxSprite;
    private var overlay:FlxSprite;

    override public function create():Void
    {
        super.create();

        selectedSomething = false;
        FlxG.mouse.visible = true;

        // Background
        background = new FlxSprite();

        background.loadGraphic(
            "assets/images/menu-ui/menuBG.png"
        );

        background.setGraphicSize(
            FlxG.width,
            FlxG.height
        );

        background.updateHitbox();
        background.screenCenter();

        add(background);

        // Magenta effect
        magenta = new FlxSprite();

        magenta.loadGraphic(
            "assets/images/menu-ui/menuBG.png"
        );

        magenta.setGraphicSize(
            FlxG.width,
            FlxG.height
        );

        magenta.updateHitbox();
        magenta.screenCenter();

        magenta.color = 0xFFFD719B;
        magenta.alpha = 0;

        add(magenta);

        // Dark overlay
        overlay = new FlxSprite();

        overlay.makeGraphic(
            FlxG.width,
            FlxG.height,
            FlxColor.fromRGB(0, 0, 0, 110)
        );

        add(overlay);

        // Title
        var title = new FlxText(
            0,
            55,
            FlxG.width,
            "SAXE ENGINE"
        );

        title.setFormat(
            null,
            52,
            FlxColor.WHITE,
            FlxTextAlign.CENTER
        );

        add(title);

        // Subtitle
        var subtitle = new FlxText(
            0,
            120,
            FlxG.width,
            "A FRIDAY NIGHT FUNKIN' ENGINE"
        );

        subtitle.setFormat(
            null,
            18,
            FlxColor.WHITE,
            FlxTextAlign.CENTER
        );

        add(subtitle);

        // Menu sprites
        menuItems = new FlxTypedGroup<FlxSprite>();
        add(menuItems);

        var startY:Float = 230;
        var spacing:Float = 120;

        for (i in 0...options.length)
        {
            var name = options[i];

            var item = new FlxSprite();

            var imagePath =
                "assets/images/mainmenu/menu_" +
                name + ".png";

            var xmlPath =
                "assets/images/mainmenu/menu_" +
                name + ".xml";

            // Load PNG + XML atlas
            item.frames = FlxAtlasFrames.fromSparrow(
                imagePath,
                xmlPath
            );

            // Actual prefixes from the XML files
            item.animation.addByPrefix(
                "idle",
                name + " basic",
                24,
                true
            );

            item.animation.addByPrefix(
                "selected",
                name + " white",
                24,
                true
            );

            item.animation.play("idle");

            // Size
            item.scale.set(0.65, 0.65);
            item.updateHitbox();

            // Position
            item.x = (FlxG.width - item.width) / 2;
            item.y = startY + (i * spacing);

            item.ID = i;
            item.antialiasing = true;

            menuItems.add(item);
        }

        // Version
        var version = new FlxText(
            12,
            FlxG.height - 30,
            FlxG.width,
            "Saxe Engine 0.1.0"
        );

        version.setFormat(
            null,
            14,
            FlxColor.GRAY,
            FlxTextAlign.LEFT
        );

        add(version);

        // Initial selection
        if (curSelected < 0 || curSelected >= options.length)
            curSelected = 0;

        changeItem(0);

        // Music
        FlxG.sound.playMusic(
            "assets/music/freakyMenu.ogg",
            0.7,
            true
        );
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        // Music volume
        if (FlxG.sound.music != null)
        {
            if (FlxG.sound.music.volume < 0.8)
            {
                FlxG.sound.music.volume += 0.5 * elapsed;

                if (FlxG.sound.music.volume > 0.8)
                    FlxG.sound.music.volume = 0.8;
            }
        }

        if (selectedSomething)
            return;

        // Keyboard navigation
        var up:Bool =
            FlxG.keys.justPressed.UP ||
            FlxG.keys.justPressed.W;

        var down:Bool =
            FlxG.keys.justPressed.DOWN ||
            FlxG.keys.justPressed.S;

        var accept:Bool =
            FlxG.keys.justPressed.ENTER ||
            FlxG.keys.justPressed.SPACE;

        var back:Bool =
            FlxG.keys.justPressed.ESCAPE;

        // Navigation
        if (up)
        {
            playSound("scrollMenu");
            changeItem(-1);
        }
        else if (down)
        {
            playSound("scrollMenu");
            changeItem(1);
        }

        // Mouse navigation
        menuItems.forEach(function(item:FlxSprite)
        {
            if (FlxG.mouse.overlaps(item))
            {
                if (curSelected != item.ID)
                {
                    playSound("scrollMenu");
                    changeItem(item.ID - curSelected);
                }

                if (FlxG.mouse.justPressed)
                    accept = true;
            }
        });

        // Back
        if (back)
        {
            playSound("cancelMenu");
            return;
        }

        // Confirm
        if (accept)
            selectItem();
    }

    private function changeItem(change:Int):Void
    {
        curSelected += change;

        while (curSelected >= options.length)
            curSelected -= options.length;

        while (curSelected < 0)
            curSelected += options.length;

        menuItems.forEach(function(item:FlxSprite)
        {
            var selected:Bool = item.ID == curSelected;

            if (selected)
            {
                item.animation.play("selected", true);
                item.scale.set(0.72, 0.72);
            }
            else
            {
                item.animation.play("idle", true);
                item.scale.set(0.65, 0.65);
            }

            item.updateHitbox();
        });
    }

    private function selectItem():Void
    {
        if (selectedSomething)
            return;

        selectedSomething = true;

        playSound("confirmMenu");

        FlxTween.tween(
            magenta,
            {alpha: 0.8},
            0.25,
            {
                ease: FlxEase.quadOut
            }
        );

        // Fade other options
        menuItems.forEach(function(item:FlxSprite)
        {
            if (item.ID != curSelected)
            {
                FlxTween.tween(
                    item,
                    {alpha: 0},
                    0.35,
                    {
                        ease: FlxEase.quadOut
                    }
                );
            }
            else
            {
                FlxTween.tween(
                    item.scale,
                    {x: 0.85, y: 0.85},
                    0.3,
                    {
                        ease: FlxEase.quadOut
                    }
                );
            }
        });

        new FlxTimer().start(2.0, function(timer)
        {
            switch (curSelected)
            {
                case 0:
                    FlxG.switchState(
                        () -> new StoryMenuState()
                    );

                case 1:
                    FlxG.switchState(
                        () -> new FreeplayState()
                    );

                case 2:
                    FlxG.openURL("https://github.com/andreferrita-del/FNF-Saxe-Engine/");
                    selectedSomething = false;

                case 3:
                    FlxG.switchState(
                        () -> new OptionsState()
                    );
            }
        });
    }

    private function playSound(name:String):Void
    {
        FlxG.sound.play(
            "assets/sounds/menus/" + name + ".ogg",
            0.7
        );
    }
}

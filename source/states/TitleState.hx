
package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.FlxSprite;
import flixel.input.gamepad.FlxGamepad;
import flixel.graphics.frames.FlxAtlasFrames;
import flixel.text.FlxText;
import flixel.text.FlxText.FlxTextAlign;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;

class TitleState extends FlxState
{
    public static var initialized:Bool = false;

    var background:FlxSprite;
    var logo:FlxSprite;
    var gfDance:FlxSprite;
    var titleText:FlxSprite;

    var danceLeft:Bool = false;
    var beatTimer:Float = 0;

    var transitioning:Bool = false;
    var titleTimer:Float = 0;

    var creditText:FlxText;
    var showCredits:Bool = true;

    override public function create():Void
    {
        super.create();

        FlxG.mouse.visible = false;

        #if android
        FlxG.android.preventDefaultKeys = [BACK];
        #end

        createBackground();
        createMusic();
        createCharacters();
        createTitlePrompt();
        createCredits();

        if (!initialized)
        {
            initialized = true;
            startIntro();
        }
        else
        {
            showCredits = false;
        }
    }

    function createBackground():Void
    {
        background = new FlxSprite();

        background.makeGraphic(
            FlxG.width,
            FlxG.height,
            FlxColor.fromRGB(15, 12, 25)
        );

        add(background);
    }

    function createMusic():Void
    {
        if (FlxG.sound.music == null)
        {
            FlxG.sound.playMusic(
                "assets/music/freakyMenu.ogg",
                0.7,
                true
            );
        }
    }

    function createCharacters():Void
    {
        // GF DANCE
        gfDance = new FlxSprite(512, 40);

        gfDance.frames = FlxAtlasFrames.fromSparrow(
            "assets/images/menu-title/gfDanceTitle.png",
            "assets/images/menu-title/gfDanceTitle.xml"
        );

        gfDance.animation.addByIndices(
            "danceLeft",
            "gfDance",
            [
                30, 0, 1, 2, 3, 4, 5, 6,
                7, 8, 9, 10, 11, 12, 13, 14
            ],
            "",
            24,
            false
        );

        gfDance.animation.addByIndices(
            "danceRight",
            "gfDance",
            [
                15, 16, 17, 18, 19, 20, 21,
                22, 23, 24, 25, 26, 27, 28, 29
            ],
            "",
            24,
            false
        );

        gfDance.antialiasing = true;
        gfDance.animation.play("danceRight");

        add(gfDance);

        // LOGO
        logo = new FlxSprite(-150, -100);

        logo.frames = FlxAtlasFrames.fromSparrow(
            "assets/images/menu-title/logoBumpin.png",
            "assets/images/menu-title/logoBumpin.xml"
        );

        logo.animation.addByPrefix(
            "bump",
            "logo bumpin",
            24,
            false
        );

        logo.animation.play("bump");

        logo.antialiasing = true;

        add(logo);
    }

    function createTitlePrompt():Void
    {
        titleText = new FlxSprite(100, 576);

        titleText.frames = FlxAtlasFrames.fromSparrow(
            "assets/images/menu-title/titleEnter.png",
            "assets/images/menu-title/titleEnter.xml"
        );

        titleText.animation.addByPrefix(
            "idle",
            "ENTER IDLE",
            24
        );

        titleText.animation.addByPrefix(
            "press",
            "ENTER PRESSED",
            24
        );

        titleText.animation.play("idle");

        titleText.antialiasing = true;
        titleText.updateHitbox();

        add(titleText);
    }

    function createCredits():Void
    {
        creditText = new FlxText(
            0,
            FlxG.height - 35,
            FlxG.width,
            "SAXE ENGINE 0.1.0",
            16
        );

        creditText.setFormat(
            null,
            16,
            FlxColor.WHITE,
            FlxTextAlign.CENTER
        );

        creditText.alpha = 0.65;

        add(creditText);
    }

    function startIntro():Void
    {
        showCredits = true;

        creditText.text = "SAXE ENGINE PRESENTS";
        creditText.alpha = 0;

        FlxTween.tween(
            creditText,
            {alpha: 1},
            1,
            {ease: FlxEase.quadInOut}
        );

        new FlxTimer().start(2.5, function(timer:FlxTimer)
        {
            FlxTween.tween(
                creditText,
                {alpha: 0},
                0.7,
                {
                    onComplete: function(tween:FlxTween)
                    {
                        creditText.text = "A Dave And Bambi Engine";

                        FlxTween.tween(
                            creditText,
                            {alpha: 0.8},
                            0.7
                        );

                        new FlxTimer().start(2.5, function(timer:FlxTimer)
                        {
                            FlxTween.tween(
                                creditText,
                                {alpha: 0},
                                0.7
                            );
                        });
                    }
                }
            );
        });
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (transitioning)
            return;

        // BPM 102
        beatTimer += elapsed;

        if (beatTimer >= 60 / 102)
        {
            beatTimer -= 60 / 102;
            beatHit();
        }

        // Title prompt color animation
        titleTimer += elapsed;

        if (titleText != null && titleText.animation.curAnim != null)
        {
            var pulse:Float = (Math.sin(titleTimer * 3) + 1) / 2;

            titleText.alpha = 0.65 + pulse * 0.35;
        }

        // Keyboard
        var pressed:Bool =
            FlxG.keys.justPressed.ENTER ||
            FlxG.keys.justPressed.SPACE;

        // Android touch
        #if mobile
        for (touch in FlxG.touches.list)
        {
            if (touch.justPressed)
            {
                pressed = true;
                break;
            }
        }
        #end

        // Mouse
        if (FlxG.mouse.justPressed)
        {
            pressed = true;
        }

        // Gamepad
        var gamepad:FlxGamepad = FlxG.gamepads.lastActive;

        if (gamepad != null)
        {
            if (gamepad.justPressed.START || gamepad.justPressed.A)
            {
                pressed = true;
            }
        }

        if (pressed)
        {
            enterGame();
        }
    }

    function beatHit():Void
    {
        danceLeft = !danceLeft;

        if (gfDance != null)
        {
            if (danceLeft)
                gfDance.animation.play("danceRight", true);
            else
                gfDance.animation.play("danceLeft", true);
        }

        if (logo != null)
        {
            logo.animation.play("bump", true);
        }
    }

    function enterGame():Void
    {
        if (transitioning)
            return;

        transitioning = true;

        if (titleText != null)
        {
            titleText.animation.play("press", true);
            titleText.alpha = 1;
        }

        FlxG.sound.play(
            "assets/sounds/menus/confirmMenu.ogg",
            0.7
        );

        FlxG.camera.flash(FlxColor.WHITE, 0.4);

        new FlxTimer().start(0.65, function(timer:FlxTimer)
        {
            FlxG.switchState(new MainMenuState());
        });
    }
}

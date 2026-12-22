
package;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.text.FlxText;
import EventParser.SaxeEvent;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.tweens.FlxTween;
import flixel.tweens.FlxEase;

import characters.Character;

class EventLoader
{
    public var events:Array<SaxeEvent> = [];
    public var eventIndex:Int = 0;
    public var active:Bool = false;

    public var PlayState:PlayState;

    private var cinematicUpper:FlxSprite;
    private var cinematicLower:FlxSprite;
    private var fadeScreen:FlxSprite;

    private var cinematicCreated:Bool = false;

    private var originalReceptorY:Array<Float> = [];

    private var trailDadEnabled:Bool = false;
    private var trailBfEnabled:Bool = false;

    private var trailTimerDad:Float = 0;
    private var trailTimerBf:Float = 0;

    private var dadTrails:Array<FlxSprite> = [];
    private var bfTrails:Array<FlxSprite> = [];

    private var trailDelay:Float = 0.05;
    private var trailLength:Int = 5;

    private var fadeTexts:Array<FlxText> = [];

    public function new(state:PlayState)
    {
        PlayState = state;
        saveReceptorPositions();
    }

    // --------------------------------------------------
    // LOAD EVENTS
    // --------------------------------------------------

    public function load(songName:String):Void
    {
        events = EventParser.load(songName);

        if (events == null)
            events = [];

        eventIndex = 0;
        active = true;

        saveReceptorPositions();

        trace("EventLoader: " + events.length + " events loaded.");
    }

    // --------------------------------------------------
    // UPDATE
    // --------------------------------------------------

    public function update(songPosition:Float):Void
    {
        if (!active || PlayState == null)
            return;

        while (eventIndex < events.length)
        {
            var event = events[eventIndex];

            if (songPosition < event.time)
                break;

            for (subEvent in event.events)
            {
                executeEvent(
                    subEvent.name,
                    subEvent.value1,
                    subEvent.value2
                );
            }

            eventIndex++;
        }

        updateTrails(FlxG.elapsed);
    }

    // --------------------------------------------------
    // EVENT DISPATCHER
    // --------------------------------------------------

    private function executeEvent(
        name:String,
        value1:String,
        value2:String
    ):Void
    {
        switch (name)
        {
            case "Set Cam Zoom":
                setCamZoom(value1, value2);

            case "Change Character":
                changeCharacter(value1, value2);

            case "Flash Camera":
                flashCamera(value1);

            case "Toggle Trail":
                toggleTrail(value1, value2);

            case "Cinematics":
                cinematics(value1, value2);

            case "Cinematics2":
                cinematics2(value1, value2);

            case "Goodbye Hud":
                goodbyeHud(value1, value2);

            case "FadeScreen":
                fadeScreenEvent(value1, value2);

            case "FadeText":
                fadeText(value1, value2);

            case "Play Animation":
                playAnimation(value1, value2);
                
            case "Opponent Fade":
                fadeCharacter(PlayState.instance.dad, value1, value2);
            case "bf fade":
                fadeCharacter(PlayState.instance.boyfriend, value1, value2);

            default:
                trace("EventLoader: Unknown event: " + name);
        }
    }

    // --------------------------------------------------
// PLAY ANIMATION
// --------------------------------------------------

private function playAnimation(
    animationName:String,
    characterName:String
):Void
{
    if (animationName == null || animationName.length == 0)
        return;

    var character:Character = null;

    switch (characterName.toLowerCase())
    {
        case "dad", "opponent":
            character = PlayState.instance.dad;

        case "bf", "boyfriend", "player":
            character = PlayState.instance.boyfriend;

        case "gf", "girlfriend":
            character = PlayState.instance.gf;

        default:
            trace("EventLoader: Unknown animation character: " + characterName);
            return;
    }

    if (character == null)
        return;

    character.playAnim(animationName, true);
}

// --------------------------------------------------
// CHARACTER FADE
// --------------------------------------------------

private function fadeCharacter(
    character:Character,
    value1:String,
    value2:String
):Void
{
    if (character == null)
        return;

    var duration:Float = parseFloat(value1, 0);
    var targetAlpha:Float = parseFloat(value2, 1);

    if (duration < 0)
        duration = 0;

    targetAlpha = Math.max(0, Math.min(1, targetAlpha));

    cancelTween(character);

    if (duration == 0)
    {
        character.alpha = targetAlpha;
        return;
    }

    FlxTween.tween(
        character,
        {alpha: targetAlpha},
        duration,
        {
            ease: FlxEase.linear
        }
    );
}

    // --------------------------------------------------
    // HELPERS
    // --------------------------------------------------

    private function parseFloat(value:String, fallback:Float = 0):Float
    {
        if (value == null || value.length == 0)
            return fallback;

        var result = Std.parseFloat(value);

        return Math.isNaN(result) ? fallback : result;
    }

    private function parseInt(value:String, fallback:Int = 0):Int
    {
        if (value == null || value.length == 0)
            return fallback;

        var result = Std.parseInt(value);

        return result == null ? fallback : result;
    }

    private function cancelTween(object:Dynamic):Void
    {
        if (object != null)
            FlxTween.cancelTweensOf(object);
    }

    // --------------------------------------------------
    // SET CAM ZOOM
    // --------------------------------------------------

    private function setCamZoom(
    value1:String,
    value2:String
):Void
{
    var zoom:Float = parseFloat(value1, -1);

    if (zoom <= 0)
        return;

    var duration:Float = parseFloat(value2, 0);

    if (duration <= 0)
    {
        PlayState.instance.defaultCamZoom = zoom;
        PlayState.instance.camGame.zoom = zoom;
        return;
    }

    cancelTween(PlayState.instance.camGame);

    PlayState.instance.defaultCamZoom = zoom;

    FlxTween.tween(
        PlayState.instance.camGame,
        {zoom: zoom},
        duration,
        {
            ease: FlxEase.sineInOut
        }
    );
}

    // --------------------------------------------------
    // CHANGE CHARACTER
    // --------------------------------------------------

    private function changeCharacter(
        value1:String,
        value2:String
    ):Void
    {
        var characterType = parseInt(value1, -1);

        if (value2 == null || value2.length == 0)
            return;

        var oldCharacter:Character = null;

        switch (characterType)
        {
            case 0:
                oldCharacter = PlayState.instance.boyfriend;

            case 1:
                oldCharacter = PlayState.instance.dad;

            case 2:
                oldCharacter = PlayState.instance.gf;

            default:
                trace("EventLoader: Invalid character type: " + value1);
                return;
        }

        if (oldCharacter == null)
            return;

        var oldX = oldCharacter.x;
        var oldY = oldCharacter.y;

        var isPlayer = characterType == 0;

        var newCharacter = new Character(
            oldX,
            oldY,
            value2,
            isPlayer
        );

        newCharacter.cameras = [PlayState.instance.camGame];

        PlayState.instance.remove(oldCharacter, true);
        oldCharacter.destroy();

        PlayState.instance.add(newCharacter);

        switch (characterType)
        {
            case 0:
                PlayState.instance.boyfriend = newCharacter;

            case 1:
                PlayState.instance.dad = newCharacter;

            case 2:
                PlayState.instance.gf = newCharacter;
        }

        trace("EventLoader: Character changed to " + value2);
    }

    // --------------------------------------------------
    // FLASH CAMERA
    // --------------------------------------------------

    private function flashCamera(value1:String):Void
    {
        var duration = parseFloat(value1, 0.5);

        if (duration <= 0)
            duration = 0.5;

        var flash = new FlxSprite(-10, -10);

        flash.makeGraphic(
            FlxG.width + 20,
            FlxG.height + 20,
            FlxColor.WHITE
        );

        flash.scrollFactor.set(0, 0);
        flash.cameras = [PlayState.instance.camHUD];
        flash.alpha = 1;

        PlayState.instance.add(flash);

        FlxTween.tween(
            flash,
            {alpha: 0},
            duration,
            {
                ease: FlxEase.linear,
                onComplete: function(_)
                {
                    PlayState.instance.remove(flash, true);
                    flash.destroy();
                }
            }
        );
    }

    // --------------------------------------------------
    // CINEMATIC BARS
    // --------------------------------------------------

    private function createCinematicBars():Void
    {
        if (cinematicCreated)
            return;

        cinematicUpper = new FlxSprite(0, -120);
        cinematicUpper.makeGraphic(
            FlxG.width,
            120,
            FlxColor.BLACK
        );

        cinematicUpper.scrollFactor.set(0, 0);
        cinematicUpper.cameras = [PlayState.instance.camHUD];

        cinematicLower = new FlxSprite(0, FlxG.height);
        cinematicLower.makeGraphic(
            FlxG.width,
            120,
            FlxColor.BLACK
        );

        cinematicLower.scrollFactor.set(0, 0);
        cinematicLower.cameras = [PlayState.instance.camHUD];

        PlayState.instance.add(cinematicUpper);
        PlayState.instance.add(cinematicLower);

        cinematicCreated = true;
    }

    // --------------------------------------------------
    // RECEPTOR POSITIONS
    // --------------------------------------------------

    private function saveReceptorPositions():Void
    {
        originalReceptorY = [];

        if (PlayState.instance == null || PlayState.instance.strumLineNotes == null)
            return;

        for (receptor in PlayState.instance.strumLineNotes.members)
        {
            if (receptor == null)
                continue;

            originalReceptorY.push(receptor.y);
        }
    }

    private function moveReceptors(targetY:Float):Void
    {
        if (PlayState.instance.strumLineNotes == null)
            return;

        for (receptor in PlayState.instance.strumLineNotes.members)
        {
            if (receptor == null)
                continue;

            cancelTween(receptor);

            FlxTween.tween(
                receptor,
                {y: targetY+350},
                0.5,
                {
                    ease: FlxEase.sineInOut
                }
            );
        }
    }

    private function restoreReceptors():Void
    {
        if (PlayState.instance.strumLineNotes == null)
            return;

        var index = 0;

        for (receptor in PlayState.instance.strumLineNotes.members)
        {
            if (receptor == null)
                continue;

            if (index >= originalReceptorY.length)
                break;

            cancelTween(receptor);

            FlxTween.tween(
                receptor,
                {y: originalReceptorY[index]},
                0.5,
                {
                    ease: FlxEase.sineInOut
                }
            );

            index++;
        }
    }

    // --------------------------------------------------
    // HUD
    // --------------------------------------------------

    private function cinematicHud(alpha:Float):Void
    {
        var objects:Array<Dynamic> = [
            PlayState.instance.healthBar,
            PlayState.instance.scoreTxt,
            PlayState.instance.healthTxt,
            PlayState.instance.songTxt
        ];

        for (object in objects)
        {
            if (object == null)
                continue;

            cancelTween(object);

            FlxTween.tween(
                object,
                {alpha: alpha},
                0.5,
                {
                    ease: FlxEase.linear
                }
            );
        }
    }

    // --------------------------------------------------
    // CINEMATICS
    // --------------------------------------------------

    private function cinematics(
        value1:String,
        value2:String
    ):Void
    {
        var start = parseInt(value1, 0);
        var finish = parseInt(value2, 0);

        createCinematicBars();

        if (start == 1)
        {
            var targetY = PlayState.instance.downScroll ? 530 : 120;

            cancelTween(cinematicUpper);
            cancelTween(cinematicLower);

            FlxTween.tween(
                cinematicUpper,
                {
                    y: PlayState.instance.downScroll ? -50 : 0
                },
                0.5,
                {
                    ease: FlxEase.sineInOut
                }
            );

            FlxTween.tween(
                cinematicLower,
                {
                    y: PlayState.instance.downScroll ? 650 : 600
                },
                0.5,
                {
                    ease: FlxEase.sineInOut
                }
            );

            moveReceptors(targetY);
            cinematicHud(0);
        }

        if (finish == 2)
        {
            cancelTween(cinematicUpper);
            cancelTween(cinematicLower);

            FlxTween.tween(
                cinematicUpper,
                {y: -120},
                0.5,
                {
                    ease: FlxEase.sineInOut
                }
            );

            FlxTween.tween(
                cinematicLower,
                {y: FlxG.height},
                0.5,
                {
                    ease: FlxEase.sineInOut
                }
            );

            restoreReceptors();
            cinematicHud(1);
        }
    }

    // --------------------------------------------------
    // CINEMATICS 2
    // --------------------------------------------------

    private function cinematics2(
        value1:String,
        value2:String
    ):Void
    {
        var start = parseInt(value1, 0);
        var finish = parseInt(value2, 0);

        if (start == 1)
            cinematicHud(0);

        if (finish == 2)
            cinematicHud(1);
    }

    // --------------------------------------------------
    // GOODBYE HUD
    // --------------------------------------------------

    private function goodbyeHud(
        value1:String,
        value2:String
    ):Void
    {
        var alpha = parseFloat(value1, 0);
        var duration = parseFloat(value2, 1);

        alpha = Math.max(0, Math.min(1, alpha));

        if (duration < 0)
            duration = 0;

        cancelTween(PlayState.instance.camHUD);

        FlxTween.tween(
            PlayState.instance.camHUD,
            {alpha: alpha},
            duration,
            {
                ease: FlxEase.linear
            }
        );
    }

    // --------------------------------------------------
    // FADE SCREEN
    // --------------------------------------------------

    private function createFadeScreen():Void
    {
        if (fadeScreen != null)
            return;

        fadeScreen = new FlxSprite(-10, -10);

        fadeScreen.makeGraphic(
            FlxG.width + 20,
            FlxG.height + 20,
            FlxColor.BLACK
        );

        fadeScreen.scrollFactor.set(0, 0);
        fadeScreen.cameras = [PlayState.instance.camHUD];
        fadeScreen.alpha = 0;

        PlayState.instance.add(fadeScreen);
    }

    private function fadeScreenEvent(
        value1:String,
        value2:String
    ):Void
    {
        createFadeScreen();

        var targetAlpha = parseFloat(value1, 0);
        var duration = parseFloat(value2, 1);

        targetAlpha = Math.max(0, Math.min(1, targetAlpha));

        if (duration < 0)
            duration = 0;

        cancelTween(fadeScreen);

        FlxTween.tween(
            fadeScreen,
            {alpha: targetAlpha},
            duration,
            {
                ease: FlxEase.linear
            }
        );
    }

    // --------------------------------------------------
    // FADE TEXT
    // --------------------------------------------------

    private function fadeText(
        value1:String,
        value2:String
    ):Void
    {
        if (value1 == null || value1.length == 0)
            return;

        var duration = parseFloat(value2, 2);

        if (duration < 0)
            duration = 0;

        var text = new FlxText(
            0,
            FlxG.height * 0.5 - 30,
            FlxG.width,
            value1,
            40
        );

        text.setFormat(
    null,
    40,
    FlxColor.fromRGB(174, 174, 174),
    "center"
        );

        text.scrollFactor.set(0, 0);
        text.cameras = [PlayState.instance.camHUD];
        text.alpha = 0;

        PlayState.instance.add(text);
        fadeTexts.push(text);

        FlxTween.tween(
            text,
            {alpha: 1},
            0.25,
            {
                ease: FlxEase.linear,
                onComplete: function(_)
                {
                    new FlxTimer().start(duration, function(_)
                    {
                        if (PlayState == null)
                            return;

                        FlxTween.tween(
                            text,
                            {alpha: 0},
                            0.5,
                            {
                                ease: FlxEase.linear,
                                onComplete: function(_)
                                {
                                    if (PlayState != null)
                                        PlayState.instance.remove(text, true);

                                    text.destroy();
                                    fadeTexts.remove(text);
                                }
                            }
                        );
                    });
                }
            }
        );
    }

    // --------------------------------------------------
    // TOGGLE TRAIL
    // --------------------------------------------------

    private function toggleTrail(
        value1:String,
        value2:String
    ):Void
    {
        trailDadEnabled = parseInt(value1, 0) == 1;
        trailBfEnabled = parseInt(value2, 0) == 1;

        if (!trailDadEnabled)
            clearTrails(dadTrails);

        if (!trailBfEnabled)
            clearTrails(bfTrails);

        trailTimerDad = 0;
        trailTimerBf = 0;
    }

    private function updateTrails(elapsed:Float):Void
    {
        if (trailDadEnabled && PlayState.instance.dad != null)
        {
            trailTimerDad += elapsed;

            if (trailTimerDad >= trailDelay)
            {
                trailTimerDad = 0;

                createTrail(
                    PlayState.instance.dad,
                    dadTrails,
                    0xFFFF00FF
                );
            }
        }

        if (trailBfEnabled && PlayState.instance.boyfriend != null)
        {
            trailTimerBf += elapsed;

            if (trailTimerBf >= trailDelay)
            {
                trailTimerBf = 0;

                createTrail(
                    PlayState.instance.boyfriend,
                    bfTrails,
                    0xFFFF3D6E
                );
            }
        }

        updateTrailAlpha(dadTrails, elapsed);
        updateTrailAlpha(bfTrails, elapsed);
    }

    private function createTrail(
        character:Character,
        trailList:Array<FlxSprite>,
        tint:Int
    ):Void
    {
        if (character == null || character.frame == null)
            return;

        var trail = new FlxSprite(character.x, character.y);

        trail.frames = character.frames;
        trail.frame = character.frame;

        trail.scale.copyFrom(character.scale);
        trail.offset.copyFrom(character.offset);
        trail.origin.copyFrom(character.origin);

        trail.angle = character.angle;
        trail.flipX = character.flipX;
        trail.flipY = character.flipY;

        trail.color = tint;
        trail.alpha = 0.6;

        trail.scrollFactor.copyFrom(character.scrollFactor);
        trail.cameras = [PlayState.instance.camGame];

        PlayState.instance.add(trail);

        trailList.push(trail);

        while (trailList.length > trailLength)
        {
            var oldTrail = trailList.shift();

            if (oldTrail != null)
            {
                PlayState.instance.remove(oldTrail, true);
                oldTrail.destroy();
            }
        }
    }

    private function updateTrailAlpha(
        trailList:Array<FlxSprite>,
        elapsed:Float
    ):Void
    {
        for (trail in trailList)
        {
            if (trail == null)
                continue;

            trail.alpha -= elapsed * 0.8;
        }

        var i = trailList.length - 1;

        while (i >= 0)
        {
            var trail = trailList[i];

            if (trail == null || trail.alpha <= 0)
            {
                if (trail != null)
                {
                    PlayState.instance.remove(trail, true);
                    trail.destroy();
                }

                trailList.splice(i, 1);
            }

            i--;
        }
    }

    private function clearTrails(trailList:Array<FlxSprite>):Void
    {
        while (trailList.length > 0)
        {
            var trail = trailList.pop();

            if (trail == null)
                continue;

            cancelTween(trail);

            PlayState.instance.remove(trail, true);
            trail.destroy();
        }
    }

    // --------------------------------------------------
    // DESTROY
    // --------------------------------------------------

    public function destroy():Void
    {
        active = false;

        if (PlayState.instance != null)
        {
            if (cinematicUpper != null)
            {
                cancelTween(cinematicUpper);
                PlayState.instance.remove(cinematicUpper, true);
                cinematicUpper.destroy();
                cinematicUpper = null;
            }

            if (cinematicLower != null)
            {
                cancelTween(cinematicLower);
                PlayState.instance.remove(cinematicLower, true);
                cinematicLower.destroy();
                cinematicLower = null;
            }

            if (fadeScreen != null)
            {
                cancelTween(fadeScreen);
                PlayState.instance.remove(fadeScreen, true);
                fadeScreen.destroy();
                fadeScreen = null;
            }

            clearTrails(dadTrails);
            clearTrails(bfTrails);

            for (text in fadeTexts)
            {
                if (text == null)
                    continue;

                cancelTween(text);
                PlayState.instance.remove(text, true);
                text.destroy();
            }
        }

        fadeTexts = [];
        events = [];
        eventIndex = 0;

        PlayState = null;
    }
}

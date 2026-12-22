
package characters;

import flixel.FlxG;
import flixel.FlxObject;
import flixel.FlxState;
import flixel.util.FlxColor;
import flixel.util.FlxTimer;
import flixel.input.gamepad.FlxGamepad;
import characters.Character;

class GameOverState extends FlxState
{
    public var boyfriend:Character;
    public var camFollow:FlxObject;

    public var boyfriendX:Float;
    public var boyfriendY:Float;
    public var boyname:String;

    var isEnding:Bool = false;
    var startedMusic:Bool = false;
    var cameraFollowStarted:Bool = false;

    var gameCamera:flixel.FlxCamera;

    public function new(x:Float, y:Float, character:String)
    {
        super();

        boyfriendX = x;
        boyfriendY = y;
        boyname = character;
    }

    override public function create():Void
    {
        super.create();

        var playState = PlayState.instance;

        if (playState != null)
            gameCamera = playState.camGame;
        else
            gameCamera = FlxG.camera;

        Conductor.songPosition = 0;
        Conductor.changeBPM(100);

        var characterName = boyname;

        if (PlayState.SONG != null &&
            PlayState.SONG.player1 != null &&
            PlayState.SONG.player1.length > 0)
        {
            characterName = PlayState.SONG.player1;
        }

        boyfriend = new Character(
            boyfriendX,
            boyfriendY,
            characterName,
            true
        );

        boyfriend.cameras = [gameCamera];

        add(boyfriend);

        camFollow = new FlxObject(
            boyfriend.getGraphicMidpoint().x,
            boyfriend.getGraphicMidpoint().y,
            1,
            1
        );

        add(camFollow);

        gameCamera.scroll.set();
        gameCamera.target = null;

        boyfriend.playAnim("firstDeath", true);

        FlxG.sound.play("assets/sounds/fnf_loss_sfx");
    }

    override public function update(elapsed:Float):Void
    {
        super.update(elapsed);

        if (boyfriend == null || boyfriend.animation.curAnim == null)
            return;

        var anim = boyfriend.animation.curAnim;

        if (
            anim.name == "firstDeath" &&
            anim.curFrame >= 12 &&
            !cameraFollowStarted
        )
        {
            cameraFollowStarted = true;

            gameCamera.follow(
                camFollow,
                LOCKON,
                0.01
            );
        }

        if (
            anim.name == "firstDeath" &&
            anim.finished &&
            !startedMusic
        )
        {
            startedMusic = true;

            FlxG.sound.playMusic(
                "assets/music/gameOver",
                1,
                true
            );
        }

        if (
            FlxG.sound.music != null &&
            FlxG.sound.music.playing
        )
        {
            Conductor.songPosition = FlxG.sound.music.time;
        }

        if (isEnding)
            return;

        var accept = FlxG.keys.justPressed.ENTER;
        var back = FlxG.keys.justPressed.ESCAPE;

        var gamepad:FlxGamepad = FlxG.gamepads.lastActive;

        if (gamepad != null)
        {
            if (gamepad.justPressed.A)
                accept = true;

            if (gamepad.justPressed.B)
                back = true;
        }

        #if mobile
        for (touch in FlxG.touches.list)
        {
            if (touch.justPressed)
            {
                if (touch.x < FlxG.width * 0.25)
                    back = true;
                else
                    accept = true;
            }
        }
        #end

        if (accept)
        {
            endGameOver();
            return;
        }

        if (back)
        {
            returnToMenu();
            return;
        }
    }

    function returnToMenu():Void
    {
        if (isEnding)
            return;

        isEnding = true;

        FlxG.sound.music.stop();

        FlxG.switchState(
            () -> new states.FreeplayState()
        );
    }

    function endGameOver():Void
    {
        if (isEnding)
            return;

        isEnding = true;

        boyfriend.playAnim("deathConfirm", true);

        FlxG.sound.music.stop();

        FlxG.sound.play("assets/music/gameOverEnd");

        new FlxTimer().start(0.7, function(timer:FlxTimer)
        {
            gameCamera.fade(
                FlxColor.BLACK,
                2,
                false,
                function()
                {
                    FlxG.sound.music.stop();

                    var songName = PlayState.SONG.song;

                    FlxG.switchState(
                        () -> new PlayState(songName)
                    );
                }
            );
        });
    }

    override public function destroy():Void
    {
        boyfriend = null;
        camFollow = null;
        gameCamera = null;

        super.destroy();
    }
}

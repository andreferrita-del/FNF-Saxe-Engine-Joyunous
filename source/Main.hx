package;

import openfl.display.Sprite;
import flixel.FlxGame;
import states.TitleState;

class Main extends Sprite
{
    public function new()
    {
        super();

        ErrorHandler.init();

        addChild(new FlxGame(
            1280,
            720,
            TitleState,
            60,
            60,
            true
        ));
    }
}

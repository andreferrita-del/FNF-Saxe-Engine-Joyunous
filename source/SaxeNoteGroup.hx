package;

import flixel.group.FlxGroup.FlxTypedGroup;

class SaxeNoteGroup extends FlxTypedGroup<Note>
{
    private var renderList:Array<Note> = [];

    public function new()
    {
        super();
    }

    public function beginRender():Void
    {
        renderList.resize(0);
    }

    public function addRender(note:Note):Void
    {
        renderList.push(note);
    }

    override public function draw():Void
    {
        for (note in renderList)
        {
            if (note != null && note.exists && note.visible)
                note.draw();
        }
    }

    override public function clear():Void
    {
        super.clear();
        beginRender();
    }
}

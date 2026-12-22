
package options;

class VisualsUISubState extends BaseOptionsMenu
{
    public function new()
    {
        var options:Array<Option> = [];

        options.push(new Option("Note Splashes", "Enables particles when hitting notes.", "noteSplashes", "bool", true));
        options.push(new Option("Hide HUD", "Hides most gameplay interface elements.", "hideHud", "bool", false));
        options.push(new Option("Time Bar", "Chooses what the time bar displays.", "timeBarType", "string", "Time Left", ["Time Left", "Time Elapsed", "Song Name", "Disabled"]));
        options.push(new Option("Flashing Lights", "Enables visual flashing effects.", "flashing", "bool", true));
        options.push(new Option("Camera Zooms", "Enables camera zoom effects on beats.", "camZooms", "bool", true));
        options.push(new Option("Score Text Zoom", "Enables score text animations when hitting notes.", "scoreZoom", "bool", true));

        var health = new Option("Health Bar Transparency", "Changes the health bar transparency.", "healthBarAlpha", "percent", 1);
        health.minValue = 0;
        health.maxValue = 1;
        health.changeValue = 0.1;
        health.decimals = 1;
        health.displayFormat = "%v%";
        options.push(health);

        options.push(new Option("FPS Counter", "Shows or hides the FPS counter.", "showFPS", "bool", true));

        options.push(new Option("Pause Screen Song", "Chooses the music played in the pause menu.", "pauseMusic", "string", "Tea Time", ["None", "Breakfast", "Tea Time"]));

        options.push(new Option("Combo Stacking", "Allows ratings and combo numbers to stack.", "comboStacking", "bool", true));

        super("Visuals and UI", options);
    }
}

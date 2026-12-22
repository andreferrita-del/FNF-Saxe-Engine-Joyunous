package mobile.options;

import options.BaseOptionsMenu;
import options.Option;

class MobileOptionsSubState extends BaseOptionsMenu
{
    public function new()
    {
        var mobileOptions:Array<Option> = [];

        #if TOUCH_CONTROLS
        var alphaOption = new Option(
            "MobilePad Alpha:",
            "Changes the transparency of mobile controls.",
            "mobilePadAlpha",
            "percent",
            0.6
        );
        alphaOption.minValue = 0;
        alphaOption.maxValue = 1;
        alphaOption.changeValue = 0.1;
        alphaOption.decimals = 1;
        mobileOptions.push(alphaOption);

        var extraControls = new Option(
            "Extra Controls:",
            "Controls the number of additional mobile buttons.",
            "extraKeys",
            "int",
            2
        );
        extraControls.minValue = 0;
        extraControls.maxValue = 4;
        extraControls.changeValue = 1;
        mobileOptions.push(extraControls);

        var hitboxLocation = new Option(
            "Extra Control Location:",
            "Choose the position of additional controls.",
            "hitboxLocation",
            "string",
            "Bottom",
            ["Bottom", "Top", "Middle"]
        );
        mobileOptions.push(hitboxLocation);

        var hitboxMode = new Option(
            "Hitbox Mode:",
            "Choose the mobile hitbox style.",
            "hitboxmode",
            "string",
            "New",
            ["Classic", "New"]
        );
        mobileOptions.push(hitboxMode);

        var hitboxDesign = new Option(
            "Hitbox Design:",
            "Choose the appearance of mobile hitboxes.",
            "hitboxtype",
            "string",
            "Gradient",
            ["Gradient", "No Gradient", "No Gradient (Old)"]
        );
        mobileOptions.push(hitboxDesign);

        var hitboxHint = new Option(
            "Hitbox Hint:",
            "Enable or disable hitbox hints.",
            "hitboxhint",
            "bool",
            false
        );
        mobileOptions.push(hitboxHint);

        var hitboxAlpha = new Option(
            "Hitbox Opacity:",
            "Changes the opacity of mobile hitboxes.",
            "hitboxalpha",
            "float",
            0.7
        );
        hitboxAlpha.minValue = 0;
        hitboxAlpha.maxValue = 1;
        hitboxAlpha.changeValue = 0.1;
        hitboxAlpha.decimals = 1;
        mobileOptions.push(hitboxAlpha);
        #end

        super("Mobile Options", mobileOptions);
    }
}

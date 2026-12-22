
package scripting;

// --------------------------------------------------
// TOKEN TYPES
// --------------------------------------------------

enum SXCTokenType
{
    // Literals
    NUMBER;
    STRING;
    IDENTIFIER;

    // Keywords
    VAR;
    CONST;
    FUNCTION;
    RETURN;

    IF;
    ELSE;
    WHILE;
    FOR;

    TRUE;
    FALSE;
    NULL;

    // Arithmetic operators
    PLUS;
    MINUS;
    MULTIPLY;
    DIVIDE;
    MODULO;

    // Comparison and assignment
    ASSIGN;
    EQUAL;
    NOT_EQUAL;

    GREATER;
    GREATER_EQUAL;
    LESS;
    LESS_EQUAL;

    // Logical operators
    AND;
    OR;
    NOT;

    // Parentheses
    LEFT_PAREN;
    RIGHT_PAREN;

    // Braces
    LEFT_BRACE;
    RIGHT_BRACE;

    // Brackets
    LEFT_BRACKET;
    RIGHT_BRACKET;

    // Punctuation
    COMMA;
    DOT;
    SEMICOLON;

    // End of file
    EOF;
}

// --------------------------------------------------
// TOKEN
// --------------------------------------------------

class SXCToken
{
    public var type:SXCTokenType;
    public var lexeme:String;
    public var literal:SXCValue;

    public var line:Int;
    public var column:Int;

    public function new(
        type:SXCTokenType,
        lexeme:String,
        literal:SXCValue = null,
        line:Int = 1,
        column:Int = 1
    )
    {
        this.type = type;
        this.lexeme = lexeme;
        this.literal = literal;

        this.line = line;
        this.column = column;
    }

    public function toString():String
    {
        return Std.string(type) + " " + lexeme;
    }
}

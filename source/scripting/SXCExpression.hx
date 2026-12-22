
package scripting;

enum SXCExpression
{
    // Literal values: 10, "Hello", true, null.
    Literal(value:SXCValue);

    // Variable access: score
    Variable(name:String);

    // Variable assignment: score = 100
    Assign(name:String, value:SXCExpression);

    // Unary operations: -value, !condition
    Unary(op:SXCToken, right:SXCExpression);

    // Binary operations: a + b, a > b
    Binary(
        left:SXCExpression,
        op:SXCToken,
        right:SXCExpression
    );

    // Logical operations: a && b, a || b
    Logical(
        left:SXCExpression,
        op:SXCToken,
        right:SXCExpression
    );

    // Grouping: (a + b)
    Grouping(expression:SXCExpression);

    // Function call: playAnim("idle")
    Call(
        callee:SXCExpression,
        arguments:Array<SXCExpression>
    );

    // Property access: character.x
    Get(
        object:SXCExpression,
        name:String
    );

    // Property assignment: character.x = 100
    Set(
        object:SXCExpression,
        name:String,
        value:SXCExpression
    );
}

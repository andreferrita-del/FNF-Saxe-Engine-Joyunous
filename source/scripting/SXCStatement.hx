
package scripting;

enum SXCStatement
{
    // Expression: score = score + 1;
    Expression(expression:SXCExpression);

    // Variable declaration: var score = 0;
    Var(
        name:String,
        initializer:SXCExpression
    );

    // Constant declaration: const speed = 2;
    Const(
        name:String,
        initializer:SXCExpression
    );

    // Block: { ... }
    Block(statements:Array<SXCStatement>);

    // Condition: if (...) { ... } else { ... }
    If(
        condition:SXCExpression,
        thenBranch:SXCStatement,
        elseBranch:SXCStatement
    );

    // Loop: while (...) { ... }
    While(
        condition:SXCExpression,
        body:SXCStatement
    );

    // Function declaration.
    Function(
        name:String,
        parameters:Array<String>,
        body:Array<SXCStatement>
    );

    // Return from a function.
    Return(value:SXCExpression);
}

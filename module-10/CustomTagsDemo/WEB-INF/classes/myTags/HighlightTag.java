/*
 * Name: Garvin Stewart
 * Date: 12/20/2026
 * Assignment: CSD 430 Module 10 - Creating Custom Tags (code segments)
 * Purpose: Simple tag handler that reads its body and writes it back in upper case inside a highlighted span.
 *
 * Code written with help from Claude (Anthropic AI); body-processing approach follows the
 * SimpleWriter example in the Java EE 5 tutorial (Oracle, n.d.).
 */
package myTags;

import java.io.IOException;
import java.io.StringWriter;
import javax.servlet.jsp.JspException;
import javax.servlet.jsp.tagext.JspFragment;
import javax.servlet.jsp.tagext.SimpleTagSupport;

public class HighlightTag extends SimpleTagSupport {

    // Background color for the highlight; optional attribute with a default
    private String color = "yellow";

    public void setColor(String color) {
        this.color = color;
    }

    @Override
    public void doTag() throws JspException, IOException {
        JspFragment body = getJspBody();

        // A tag used with no body has nothing to highlight
        if (body == null) {
            return;
        }

        // Run the body into a buffer instead of straight to the page
        StringWriter bodyText = new StringWriter();
        body.invoke(bodyText);

        // Write the processed body back to the page
        getJspContext().getOut().print(
            "<span style=\"background-color:" + color + "\">"
            + bodyText.toString().toUpperCase()
            + "</span>");
    }
}

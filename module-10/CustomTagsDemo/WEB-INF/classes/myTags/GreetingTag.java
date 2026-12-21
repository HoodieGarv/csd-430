/*
 * Name: Garvin Stewart
 * Date: 12/20/2026
 * Assignment: CSD 430 Module 10 - Creating Custom Tags (code segments)
 * Purpose: Simple tag handler that prints a greeting for the name passed in its attribute.
 *
 * Code written with help from Claude (Anthropic AI); pattern follows the
 * SimpleTagSupport examples in the Java EE 5 tutorial (Oracle, n.d.).
 */
package myTags;

import java.io.IOException;
import javax.servlet.jsp.JspException;
import javax.servlet.jsp.JspWriter;
import javax.servlet.jsp.tagext.SimpleTagSupport;

public class GreetingTag extends SimpleTagSupport {

    // Value of the "name" attribute; the container calls the setter below
    private String visitorName = "Guest";

    // Setter name must match the attribute name declared in the TLD (name -> setName)
    public void setName(String name) {
        if (name != null && !name.trim().isEmpty()) {
            this.visitorName = name.trim();
        }
    }

    // doTag() is the only lifecycle method a simple tag needs
    @Override
    public void doTag() throws JspException, IOException {
        JspWriter out = getJspContext().getOut();
        out.print("<p>Welcome, <strong>" + escapeHtml(visitorName) + "</strong>!</p>");
    }

    // Escape user-supplied text so the tag cannot be used to inject HTML or script
    private String escapeHtml(String text) {
        return text.replace("&", "&amp;")
                   .replace("<", "&lt;")
                   .replace(">", "&gt;")
                   .replace("\"", "&quot;");
    }
}

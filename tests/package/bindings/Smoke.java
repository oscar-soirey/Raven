import static raven.R.*;

/** The jar of Raven: the library is taken out of it, loads and makes a window (without a screen). */
public class Smoke {
    public static void main(String[] args) {
        if (Rinit_ex(new RInitDesc().backend(R_BACKEND_NULL).headless(1)) == 0) throw new RuntimeException("Rinit_ex failed");
        int window = Rwindow_create_from_xml("<Window Title='Hi'><Button Name='quit' Text='Quit'/></Window>");
        if (Rwidget_find(window, "quit") == 0) throw new RuntimeException("the button was not found");
        System.out.println("Java: Raven " + Rget_version());
        Rshutdown();
    }
}

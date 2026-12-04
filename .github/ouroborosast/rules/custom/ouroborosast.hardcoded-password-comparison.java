import javax.servlet.http.*;

public class Test extends HttpServlet {
    protected void doPost(HttpServletRequest request, HttpServletResponse response) {
        String password = request.getParameter("password");
        // ruleid: ouroborosast.hardcoded-password-comparison
        if (!password.equals("Altoro1234")) {
            return;
        }
    }

    public static boolean isValidUser(String user, String password) {
        // ruleid: ouroborosast.hardcoded-password-comparison
        if (user.equalsIgnoreCase("jsmith") && password.equalsIgnoreCase("demo1234")) {
            return true;
        }
        return false;
    }

    public boolean literalFirst(String userPassword) {
        // ruleid: ouroborosast.hardcoded-password-comparison
        return "letmein".equals(userPassword);
    }

    public boolean safeHash(String password, String storedHash) {
        // ok: ouroborosast.hardcoded-password-comparison
        return password.equals(storedHash);
    }

    public boolean safeAction(String action) {
        // ok: ouroborosast.hardcoded-password-comparison
        return action.equals("delete");
    }

    public boolean safeEmpty(String password) {
        // ok: ouroborosast.hardcoded-password-comparison
        return password.equals("");
    }
}

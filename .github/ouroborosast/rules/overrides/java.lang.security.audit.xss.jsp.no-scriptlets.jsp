<!-- ok: no-scriptlets -->
<%@ page import="java.util.*,java.io.*"%>
<!-- ruleid: no-scriptlets -->
<% %>
<!-- ok: no-scriptlets -->
<%
/**
 This is a license comment only.
*/
%>
<select>
<!-- ok: no-scriptlets -->
<% for (String user:users){ %>
<!-- ruleid: no-scriptlets -->
<option value="<%=user%>"></option>
<!-- ok: no-scriptlets -->
<%} %>
</select>
<!-- ok: no-scriptlets -->
<%  try { %>
<!-- ok: no-scriptlets -->
<%  } catch (Exception e) { %>
<!-- ok: no-scriptlets -->
<% } else {%>
<!-- ok: no-scriptlets -->
<% } %>
<!-- ok: no-scriptlets -->
<% if (x != null && x.length() > 0){ %>
<!-- ruleid: no-scriptlets -->
<% out.print(request.getParameter("q")); %>
<!-- ruleid: no-scriptlets -->
<% if (a) { out.print(request.getParameter("q")); } %>
<!-- ruleid: no-scriptlets -->
<% if (a) { out.print(request.getParameter("q")); if (b) { %>
<!-- ruleid: no-scriptlets -->
<%
 if ( request.getParameter( "comment" ) != null )
 {
     out.println( request.getParameter( "comment" ) );
 }
 %>
<!-- ruleid: no-scriptlets -->
<%=request.getParameter("lang")%>


<%@ Page Language="C#" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Aryan Ahlawat - TryIt Hub</title>
</head>
<body style="font-family: Segoe UI, Arial, sans-serif; margin: 30px;">

    <h1>Aryan Ahlawat — TryIt Pages</h1>

    <p>Select a component below to test its functionality.</p>

    <ul>
        <li>
            <a href="<%= ResolveUrl("~/HashTryIt.aspx") %>">
                HashTryIt.aspx — Hash passwords and verify hashes
            </a>
        </li>

        <li>
            <a href="<%= ResolveUrl("~/SessionTryIt.aspx") %>">
                SessionTryIt.aspx — Store and retrieve session information
            </a>
        </li>

        <li>
            <a href="<%= ResolveUrl("~/WordFilterTryIt.aspx") %>">
                WordFilterTryIt.aspx — Filter unnecessary words
            </a>
        </li>
    </ul>

</body>
</html>

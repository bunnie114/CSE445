
<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="MemberPage.aspx.cs" Inherits="Member.MemberPage" %>

<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Pharmacy Member Dashboard</title>

    <style>
        body {
            font-family: Arial, sans-serif;
            background-color: #f6f6f6;
            margin: 0;
            color: #333;
        }

        .header {
            background-color: #a60029;
            color: white;
            padding: 20px 40px;
        }

        .header h1 {
            margin-bottom: 10px;
        }

        .container {
            max-width: 950px;
            margin: 30px auto;
            padding: 0 20px;
        }

        .section {
            background-color: white;
            padding: 25px;
            margin-bottom: 20px;
            border-radius: 8px;
            border: 1px solid #ddd;
        }

        .button {
            padding: 10px 18px;
            border: none;
            border-radius: 5px;
            font-weight: bold;
            font-size: 16px;
            cursor: pointer;
            margin: 5px 10px 5px 0;
        }

        .page-btn {
            background-color: #a60029;
            color: white;
        }

        .input-box {
            width: 95%;
            padding: 10px;
            border: 1px solid #ccc;
            border-radius: 5px;
            margin: 10px 0;
            box-sizing: border-box;
            font-family: Arial, sans-serif;
        }

        .result {
            margin-top: 15px;
            line-height: 1.6;
            overflow-wrap: anywhere;
        }

        .account-link {
            display: inline-block;
            margin-top: 10px;
            padding: 10px 15px;
            background-color: #a60029;
            color: white;
            border-radius: 5px;
            text-decoration: none;
            font-weight: bold;
        }

        .account-link:hover {
            background-color: #800020;
        }
    </style>
</head>

<body>
    <form id="form1" runat="server">

        <div class="header">
            <h1>Pharmacy Member Dashboard</h1>
            <p>Search and analyze pharmacy website content.</p>
        </div>

        <div class="container">

            <!-- Member information -->
            <div class="section">
                <h2>Welcome, Member!</h2>

                <p>
                    Username:
                    <strong>
                        <asp:Label ID="lblUsername"
                            runat="server" />
                    </strong>
                </p>

                <p>
                    Use this dashboard to analyze pharmacy
                    website information and manage your account.
                </p>
            </div>

            <!-- Website content section -->
            <div class="section">
                <h2>Website Content Analyzer</h2>

                <p>
                    Enter a pharmacy website URL or paste
                    website content for analysis.
                </p>

                <asp:TextBox ID="txtWebsiteUrl"
                    runat="server"
                    CssClass="input-box"
                    placeholder="https://example.com" />

                <asp:Button ID="btnDownload"
                    runat="server"
                    Text="Download Website"
                    CssClass="page-btn button"
                    OnClick="btnDownload_Click" />

                <p>Website content:</p>

                <asp:TextBox ID="txtContent"
                    runat="server"
                    TextMode="MultiLine"
                    Rows="8"
                    CssClass="input-box"
                    ValidateRequestMode="Disabled" />

                <div class="result">
                    <asp:Label ID="lblDownloadResult"
                        runat="server" />
                </div>
            </div>

            <!-- WordFilter section -->
            <div class="section">
                <h2>WordFilter</h2>

                <p>
                    Remove HTML tags, punctuation, and common
                    stop words from the website content above.
                </p>

                <asp:Button ID="btnFilter"
                    runat="server"
                    Text="Filter Text"
                    CssClass="page-btn button"
                    OnClick="btnFilter_Click" />

                <div class="result">
                    <h3>Filtered Result</h3>

                    <asp:Label ID="lblFilteredResult"
                        runat="server" />
                </div>
            </div>

            <!-- Account management -->
            <div class="section">
                <h2>Account Management</h2>

                <p>
                    Manage your account and update your password.
                </p>

                <a class="account-link"
                   href="../Page0/ChangePassword.aspx">
                    Change Password
                </a>
            </div>

            <!-- Navigation -->
            <div class="section">
                <h2>Navigation</h2>

                <asp:Button ID="DefaultBtn"
                    CssClass="page-btn button"
                    runat="server"
                    Text="Default Page"
                    OnClick="DefaultBtn_Click" />

                <asp:Button ID="LogoutBtn"
                    CssClass="page-btn button"
                    runat="server"
                    Text="Logout"
                    OnClick="LogoutBtn_Click" />
            </div>

        </div>

    </form>
</body>
</html>

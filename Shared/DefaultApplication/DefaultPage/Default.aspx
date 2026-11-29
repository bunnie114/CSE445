<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="DefaultPage.Default" %>

<!DOCTYPE html>

<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title>Default Page</title>
    <style type="text/css">
        body{
            background-color: #f6f6f6;
            font-family: Arial, Helvetica, sans-serif;
            margin: 0;
        }

        p{
            font-size: 17px;
        }

        .section{
            width: 80%;
            margin: 3% auto;
            padding: 25px 25px 30px 25px;
            background-color: #ffffff;
            border-radius: 5px;
        }

        .inner-section{
            width: 95%;
            margin: 3% auto 0% auto;
            background-color: #eaf4fc;
            border: 2px solid #d8e6f9;
            border-radius: 10px;
            padding: 25px;
        }

        .text{
            background-color: #dadee4;
            padding: 4px;
            border-radius: 2px;
        }

        .title{
            margin-bottom: 0px;
        }

        hr{
            margin-bottom: 25px;
            color: #f8f8f8
        }

        .button{
            padding: 10px 15px;
            border: none;
            border-radius: 5px !important;
            font-weight: bold;
            font-size: 16px;
        }

        .member-btn{
            background-color: #2a63c1;
            color: #ecfbfa;
            margin-right: 15px;
        }

        .staff-btn{
            background-color: #bf6b28;
            color: #ecfbfa;
            margin-right: 15px;
        }

        .page-btn{
            background-color: #a60029;
            color: #ecfbfa;
            margin-right: 15px;
        }

        .tryit-btn{
            background-color: #2a6339;
            color: #ecfbfa;
            margin-right: 15px;
        }

        table{
            width: 100%;
        }

        table, tr, td{
            border-collapse: collapse;
            border: 2px solid #e1e1e1;
        }

        .top-row{
            background-color: black;
            color: white;
        }

        .top-row td{
            padding: 15px;
            font-weight: bold;
            font-size: 18px;
        }

        .odd-row{
            background-color: #f9f9f9;
        }

        .even-row{
            background-color: #ffffff;
        }

        .row td{
            padding: 5px 5px 5px 15px;
            font-size: 18px;
        }

        .auto-style1 {
            width: 222px;
        }

        .message{
            display: block;
            padding: 10px 15px;
            margin: 10px 0 20px 0;
            background-color: #fdeddb;
            border: 1px solid #e38519;
            border-radius: 5px;
            font-size: 16px;
        }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <div class="section">
            <h1 class="title">About This Application</h1>
            <hr />
            <asp:Label ID="Message" class="message" runat="server" Visible="false"></asp:Label>
            <p>This is a service-oriented inventory management web application built with ASP.NET Web Forms (.NET framework). Members can login to download web-page content and filter out unecessary words from the results. Staff can login to manage the inventory of specific pharmacy stores as well as making notes for specific locations and that locations products</p>
            <h2>Navigate To:</h2>
            <div>
                <asp:Button ID="MemberRegisterBtn" CssClass="member-btn button" runat="server" Text="Register as Member" OnClick="MemberRegisterBtn_Click" />
                <asp:Button ID="MemberLoginBtn" CssClass="member-btn button" runat="server" Text="Member Login" OnClick="MemberLoginBtn_Click" />
                <asp:Button ID="StaffLoginBtn" CssClass="staff-btn button" runat="server" Text="Staff Login" OnClick="StaffLoginBtn_Click" />
                <asp:Button ID="StaffBtn" CssClass="page-btn button" runat="server" Text="Member Page" OnClick="MemberBtn_Click" />
                <asp:Button ID="MemberBtn" CssClass="page-btn button" runat="server" Text="Staff Page" OnClick="StaffBtn_Click" />
            </div>
        </div>

        <div class="section">
            <h1 class="title">TryIt Pages</h1>
            <hr />
            <p>Link to each member's TryIt page.</p>
            <p><strong>The links use the relative pathing of the Webstrar server, so they don't work locally, but they do work on the deployed default page.</strong></p>
            <div>
                <asp:Button ID="aryanBtn" CssClass="tryit-btn button" runat="server" Text="Aryan's TryIt" OnClick="aryanBtn_Click" />
                <asp:Button ID="tinaBtn" CssClass="tryit-btn button" runat="server" Text="Tina's TryIt" OnClick="tinaBtn_Click" />
                <asp:Button ID="noahBtn" CssClass="tryit-btn button" runat="server" Text="Noah's TryIt" OnClick="noahBtn_Click" />
            </div>
        </div>

        <div class="section">
            <h1 class="title">TA Test Guide and Credentials</h1>
            <hr />
            <div class="inner-section">
                <h3>Member Account:</h3>
                <p>Username: <span class="text">member1</span> &nbsp;&nbsp;&nbsp; Password: <span class="text">Member@123</span></p>
                <p>Go to MemberPage.aspx page after logging in. Cannot access without authentication or authorization.</p>
                <br />
                <h3>Staff Account:</h3>
                <p>Username: <span class="text">TA</span> &nbsp;&nbsp;&nbsp; Password: <span class="text">Cse445!</span></p>
                <p>Username: <span class="text">staff1</span> &nbsp;&nbsp;&nbsp; Password: <span class="text">Staff@123</span></p>
                <p>Go to StaffPage.aspx page after logging in. Cannot access without authentication or authorization.</p>
                <br />
                <h3>Member-Registration Test:</h3>
                <p>Go to register page and create a new account. Accounts must have a unique username and email or else the account won't be allowed.</p>
                <br />
                <h3>Access Control Test:</h3>
                <p>Navigate to /Page1/MemberPage.aspx or /Page2/StaffPage.aspx -> redirected to login page.</p>
                <p>Login as staff1, navigate to /Page1/MemberPage.aspx -> redirected to default page.</p>
                <p>Login as staff1, navigate to /Page2/StaffPage.aspx -> redirected to staff page.</p>
            </div>
        </div>

        <div class="section">
            <h1 class="title">Application and Components Summary Table</h1>
            <hr />
            <%-- Required by the assignment: contribution percentages and the deployment URL above the table. --%>
            <div class="inner-section">
                <p>Percentage of overall contribution: Aryan: 33%, Christina: 33%, Noah: 33%</p>
                <p>Deployment URL: <a href="http://webstrarportal-env.eba-uzcvm8rb.us-west-2.elasticbeanstalk.com/sites/website59/Page0/Default.aspx">http://webstrarportal-env.eba-uzcvm8rb.us-west-2.elasticbeanstalk.com/sites/website59/Page0/Default.aspx</a></p>
            </div>
            <table>
                <tr class="top-row">
                    <td>Provider</td>
                    <td class="auto-style1">Page / Component Type</td>
                    <td>Component Description (inputs / outputs)</td>
                    <td>Resources and Methods / Where Used</td>
                </tr>
                <tr class="odd-row row">
                    <td>Team</td>
                    <td class="auto-style1">ASPX page (Default.aspx)</td>
                    <td>Public home page. Introduces the application, lists all components, provides TA test credentials and test cases.</td>
                    <td>ASP.NET Web Forms, C# code-behind. Entry point for the application.</td>
                </tr>
                <tr class="even-row row">
                    <td>Aryan</td>
                    <td class="auto-style1">ASPX page (MemberPage.aspx)</td>
                    <td>Provides a secure member dashboard for downloading and filtering website content. Displays the username and provides account management and logout options. <br />Input: Website URL or text (string) <br />Output: Downloaded HTML, filtered text, or status message </td>
                    <td>Implemented using ASP.NET Web forms, C#, Forms Authentication, WCF WebDownloading, and RESTful WordFilter. Deployed on WebStrar Page1, Includes Change Password and Logout navigation.</td>
                </tr>
                <tr class="odd-row row">
                    <td>Christina</td>
                    <td class="auto-style1">ASPX page (StaffPage.aspx)</td>
                    <td>Staff-only pharmacy portal with tabs to view inventory, manage inventory (add, restock, sell, balance or remove products and stores), save and find store notes, save a preferred store, and add new staff accounts. <br />Input: Store/product IDs, quantities, note title and text, new staff username, email and password <br />Output: Inventory tables, result messages, saved notes and preferences, updated staff list </td>
                    <td>ASP.NET Web Forms, C#, Forms Authentication (staff only). Uses Noah's Inventory SOAP service, the Notes RESTful service, the preferred-store cookie, the Global.asax visit counter, and Staff.xml with passwords hashed by Aryan's DLL. Deployed on WebStrar Page2, includes Logout.</td>
                </tr>
                <tr class="even-row row">
                    <td>Noah</td>
                    <td class="auto-style1">Login/Registration</td>
                    <td>Allows new members to self-register and for staff and members to login. Provides security to prevent unauthenticated and unauthorized users from reaching the staff and member pages. <br />Input: User credentials <br />Output: Error message or redirection  </td>
                    <td>Implemented using password hashing DLL and captcha control created earlier, ASP .NET Forms Authentication, and xml files. </td>
                </tr>
                <tr class="odd-row row">
                    <td>Aryan</td>
                    <td class="auto-style1">DLL</td>
                    <td>Hashes user passwords for secure storage and verifies whether an entered password matches the saved hash. <br />Input: Password (string) <br />Output: Hashed password (string)  </td>
                    <td>Implemented using a C# class library with PBKDF2 password hashing. Used in HashTryIt.aspx to generate and verify password hashes. </td>
                </tr>
                <tr class="even-row row">
                    <td>Aryan</td>
                    <td class="auto-style1">Session</td>
                    <td>Stores temporary user information after login, such as username and selected pharmacy store. <br />Input: Username and store ID <br />Output: Stored session information or status message </td>
                    <td>Implemented using ASP.NET Session state in C#. Used in SessionTryIt.aspx to save, retrieve, and clear username and store ID.</td>
                </tr>
                <tr class="odd-row row">
                    <td>Aryan</td>
                    <td class="auto-style1">RESTful Web Service (WordFilter)</td>
                    <td>Filters unnecessary words from website content to help users find useful product information. <br />Input: Website text (string) <br />Output: Filtered text (string) </td>
                    <td>Reuses the WordFilter RESTful service from Assignment 3. Deployed on WebStrar Page8 and tested through WordFilterTryIt.aspx on Page7 </td>
                </tr>
                <tr class="even-row row">
                    <td>Christina</td>
                    <td class="auto-style1">Global.asax</td>
                    <td>Handles application-wide events. The Application_Start event initializes an application-wide visit counter when the pharmacy inventory application starts, and the Session_Start event increments it for each new visitor session. Input: Application start and session start events. Output: Visit count stored in application state, shown on the Staff page</td>
                    <td>ASP.NET Global.asax file and C# event handlers. Used on the Staff page (Page2).</td>
                </tr>
                <tr class="odd-row row">
                    <td>Christina</td>
                    <td class="auto-style1">Cookie</td>
                    <td>Stores the user's preferred or last-selected pharmacy store. Input: Store ID and store name. Output: Retrieves the saved store preference when the user returns to the application.</td>
                    <td>ASP.NET HttpCookie in C#. Used in the Staff page's Preferred Store tab and pre-fills the Store ID boxes.</td>
                </tr>
                <tr class="even-row row">
                    <td>Christina</td>
                    <td class="auto-style1">RESTful Web Service (Notes)</td>
                    <td>Allows pharmacy staff to save and retrieve notes about stores or products. SaveNotes(title, text) saves a note. RetrieveNotes(title) retrieves a previously saved note. Input: Note title and text. Output: Saved or retrieved note information.</td>
                    <td>Notes RESTful service from Assignment 3 (NotesService.ashx, GET/POST, stored in notes.xml). Used in the Staff page's Store Notes tab.</td>
                </tr>
                <tr class="even-row row">
                    <td>Noah</td>
                    <td class="auto-style1">User Control (CaptchaControl.ascx)</td>
                    <td>Generates and displays a CAPTCHA image and verifies user input. Input: User input for CAPTCHA text. Output: Result of verification.</td>
                    <td>System.Drawing, Random, and Bitmap for generating CAPTCHA image. Used in TryIt page.</td>
                </tr>
                <tr class="odd-row row">
                    <td>Noah</td>
                    <td class="auto-style1">Session State</td>
                    <td>Stores the most recently generated CAPTCHA text in session state. Input: Generated CAPTCHA text. Output: Stored CAPTCHA text.</td>
                    <td>Session state. Used in CaptchaControl.ascx.</td>
                </tr>
                <tr class="even-row row">
                    <td>Noah</td>
                    <td class="auto-style1">WSL Web Service (InventoryManagement.asmx)</td>
                    <td>Manages inventory of multiple pharmacy stores. Supports variety of CRUD operations for managing inventory of one or multiple stores at once. Inputs: Store/product IDs, product name, and quantity. Outputs: New inventory data or specific result messages.</td>
                    <td>WSDL, XML, XmlSerializer, StreamReader, and StreamWriter for interacting with XML. Used in TryIt page.</td>
                </tr>
            </table>
        </div>
    </form>
</body>
</html>

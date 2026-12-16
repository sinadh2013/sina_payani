<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="Default.aspx.cs" Inherits="admin_Default2" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 30px;
            margin: 25px 15px;
        }
        .page-card h3 {
            margin: 0 0 15px 0;
            color: #222;
            font-weight: 700;
        }
        .page-card p {
            color: #666;
            font-size: 14px;
            margin-bottom: 20px;
        }
        .btn-go-user {
            background-color: #222 !important;
            color: #D4AF37 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 26px !important;
            border-radius: 25px !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
            transition: all 0.25s ease !important;
            text-decoration: none !important;
            display: inline-block;
        }
        .btn-go-user:hover {
            background-color: #D4AF37 !important;
            color: #222 !important;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h2>Admin Sinadh</h2>
            <a href="~/uzersSina/Default.aspx" runat="server" class="btn-go-user">
                <span class="glyphicon glyphicon-arrow-left"></span> رفتن به بخش کاربری
            </a>
        </div>
    </div>
</asp:Content>
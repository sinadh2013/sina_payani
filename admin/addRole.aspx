<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="addRole.aspx.cs" Inherits="admin_addRole" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 25px;
            margin: 25px 15px;
            max-width: 700px;
        }
        .page-card h3 {
            margin: 0 0 20px 0;
            color: #222;
            font-weight: 700;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }

        .role-form-row {
            display: flex;
            gap: 10px;
            align-items: stretch;
            margin-bottom: 15px;
        }
        .role-input {
            flex: 1;
            padding: 10px 14px !important;
            border: 1px solid #ddd !important;
            border-radius: 6px !important;
            transition: border-color 0.2s;
        }
        .role-input:focus {
            border-color: #D4AF37 !important;
            outline: none !important;
            box-shadow: none !important;
        }
        .btn-add-role {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 10px 25px !important;
            border-radius: 25px !important;
            box-shadow: 0 2px 6px rgba(0,0,0,0.15);
            transition: all 0.25s ease !important;
            white-space: nowrap;
        }
        .btn-add-role:hover {
            background-color: #222 !important;
            color: #D4AF37 !important;
            transform: translateY(-2px);
        }

        .alert-style {
            display: block;
            margin-bottom: 15px;
            padding: 10px 15px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            background-color: #fff8dc;
            color: #7a6100;
            border: 1px solid #ffe58a;
        }

        .table-responsive {
            border-radius: 10px;
            overflow: hidden;
            border: 1px solid #f0f0f0;
        }
        .grid-cool {
            margin-bottom: 0;
        }
        .grid-cool th {
            background-color: #222 !important;
            color: #D4AF37 !important;
            font-weight: 600 !important;
            border: none !important;
            padding: 14px 15px !important;
            text-transform: uppercase;
            font-size: 12px;
            letter-spacing: 0.5px;
        }
        .grid-cool td {
            padding: 12px 15px !important;
            vertical-align: middle !important;
            border-color: #f5f5f5 !important;
        }
        .grid-cool tbody tr:hover {
            background-color: #fffbea !important;
        }

        @media (max-width: 500px) {
            .role-form-row {
                flex-direction: column;
            }
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h3>افزودن رول جدید</h3>

            <div class="role-form-row">
                <asp:TextBox ID="TextBox_Role" CssClass="form-control role-input" runat="server" placeholder="نام رول را وارد کنید..."></asp:TextBox>
                <asp:Button ID="Button1" runat="server" CssClass="btn btn-add-role" Text="+ افزودن رول" OnClick="Button1_Click" />
            </div>

            <asp:Label ID="Label_Alert" runat="server" CssClass="alert-style" Text=""></asp:Label>

            <div class="table-responsive">
                <asp:GridView ID="GridView1" runat="server" CssClass="table table-hover grid-cool" GridLines="None"></asp:GridView>
            </div>
        </div>
    </div>
</asp:Content>
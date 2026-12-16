<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="priceSourcesAdmin.aspx.cs" Inherits="admin_priceSourcesAdmin" ValidateRequest="false" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .page-card { background: #fff; border-radius: 12px; box-shadow: 0 4px 20px rgba(0,0,0,0.07); padding: 25px; margin: 25px 15px; }
        .page-card h3 { margin: 0 0 20px; color: #222; font-weight: 700; padding-bottom: 15px; border-bottom: 2px solid #f5f5f5; }
        .msg-box { padding: 10px 15px; border-radius: 8px; font-size: 13px; font-weight: 600; margin-bottom: 18px; }
        .msg-success { background-color: #e6f7ec; color: #28a745; }
        .msg-error { background-color: #fdecea; color: #d9534f; }

        .add-form { background-color: #fafafa; border-radius: 12px; padding: 20px; margin-bottom: 30px; }
        .add-form h4 { font-size: 15px; font-weight: 700; color: #222; margin: 0 0 16px; }
        .form-row { display: flex; flex-wrap: wrap; gap: 14px; margin-bottom: 14px; }
        .form-field { flex: 1; min-width: 220px; }
        .form-field label { display: block; font-size: 12.5px; font-weight: 600; color: #555; margin-bottom: 6px; }
        .form-field input[type="text"] { width: 100%; padding: 9px 12px; border: 1px solid #ddd; border-radius: 8px; font-size: 13.5px; box-sizing: border-box; }
        .form-help { font-size: 11px; color: #999; margin-top: 4px; display: block; }
        .btn-add { background-color: #D4AF37 !important; color: #222 !important; border: none !important; font-weight: 700 !important; padding: 10px 28px !important; border-radius: 25px !important; }

        .source-row { display: flex; align-items: center; gap: 14px; padding: 14px 16px; background: #fff; border-bottom: 1px solid #f2f2f2; }
        .source-row:last-child { border-bottom: none; }
        .source-info { flex: 1; min-width: 0; }
        .source-title { font-size: 14px; font-weight: 700; color: #222; margin-bottom: 3px; }
        .source-value { font-size: 13px; color: #333; }
        .source-meta { font-size: 11px; color: #999; margin-top: 3px; }
        .source-error { font-size: 11.5px; color: #d9534f; margin-top: 3px; }
        .source-inactive { color: #bbb; }

        .btn-fetch-now { background: #222; color: #D4AF37; border: none; padding: 5px 16px; border-radius: 18px; font-size: 12px; font-weight: 700; cursor: pointer; }
        .btn-fetch-now:hover { background: #D4AF37; color: #222; }
        .btn-toggle { background: #f0f0f0; color: #555; border: none; padding: 5px 14px; border-radius: 18px; font-size: 12px; font-weight: 600; cursor: pointer; }
        .btn-del { background: #fff; color: #d9534f; border: 1px solid #d9534f; padding: 5px 14px; border-radius: 18px; font-size: 12px; font-weight: 600; cursor: pointer; }
        #sourcesWrapper { border: 1px solid #f0f0f0; border-radius: 12px; overflow: hidden; margin-bottom: 20px; }
        .btn-fetch-all { background-color: #222 !important; color: #D4AF37 !important; border: none !important; font-weight: 700 !important; padding: 9px 24px !important; border-radius: 22px !important; margin-bottom: 16px; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <h3>مدیریت منابع قیمت (برای وصل‌کردن خودکار قیمت محصولات)</h3>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <div class="add-form">
                <h4>+ افزودن منبع قیمت جدید</h4>
                <div class="form-row">
                    <div class="form-field">
                        <label>اسم منبع</label>
                        <asp:TextBox ID="TextBoxName" runat="server" placeholder="مثلاً: قیمت سکه امامی"></asp:TextBox>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-field">
                        <label>آدرس صفحه‌ی وب</label>
                        <asp:TextBox ID="TextBoxUrl" runat="server" placeholder="https://..." Style="direction:ltr; text-align:left;"></asp:TextBox>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-field">
                        <label>الگوی Regex برای پیدا کردن عدد (باید یک گروه () داشته باشه)</label>
                        <asp:TextBox ID="TextBoxPattern" runat="server" placeholder='مثلاً: "price"\s*:\s*"?([\d,]+)"?' Style="direction:ltr; text-align:left;"></asp:TextBox>
                        <span class="form-help">اول صفحه‌ی موردنظر رو با «مشاهده‌ی کد منبع» (Ctrl+U روی صفحه در مرورگر) باز کن، دنبال جایی بگرد که عدد قیمت توش هست، و یه الگو بساز که فقط همون عدد رو توی پرانتز () بگیره.</span>
                    </div>
                </div>
                <asp:Button ID="ButtonAdd" runat="server" CssClass="btn btn-add" Text="+ افزودن منبع" OnClick="ButtonAdd_Click" />
            </div>

            <asp:Button ID="ButtonFetchAll" runat="server" CssClass="btn btn-fetch-all" Text="🔄 بروزرسانی همه‌ی منابع الان" OnClick="ButtonFetchAll_Click" />

            <div id="sourcesWrapper">
                <asp:Repeater ID="RepeaterSources" runat="server" OnItemCommand="RepeaterSources_ItemCommand">
                    <ItemTemplate>
                        <div class="source-row">
                            <div class="source-info">
                                <div class="source-title <%# (bool)Eval("IsActive") ? "" : "source-inactive" %>">
                                    <%#: Eval("Name") %> <%# (bool)Eval("IsActive") ? "" : "(غیرفعال)" %>
                                </div>
                                <div class="source-value">
                                    مقدار فعلی:
                                    <%# Eval("CurrentValue") == null ? "هنوز خونده نشده" : String.Format("{0:N0}", Eval("CurrentValue")) %>
                                </div>
                                <div class="source-meta">
                                    آخرین بروزرسانی: <%# Eval("LastFetchTime") == null ? "-" : Eval("LastFetchTime") %>
                                </div>
                                <asp:Literal runat="server" Visible='<%# Eval("LastFetchError") != null %>'
                                    Text='<%# "⚠ " + Eval("LastFetchError") %>' EnableTheming="false" />
                            </div>
                            <div>
                                <asp:LinkButton runat="server" CssClass="btn-fetch-now" CommandName="FetchNow" CommandArgument='<%# Eval("SourceId") %>'>بروزرسانی الان</asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn-toggle" CommandName="ToggleActive" CommandArgument='<%# Eval("SourceId") %>'><%# (bool)Eval("IsActive") ? "غیرفعال کن" : "فعال کن" %></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn-del" CommandName="DeleteSource" CommandArgument='<%# Eval("SourceId") %>' OnClientClick="return confirm('این منبع حذف بشه؟ محصولات وصل‌شده به این منبع، وابستگی‌شون حذف می‌شه ولی قیمت فعلی‌شون دست‌نخورده می‌مونه.');">حذف</asp:LinkButton>
                            </div>
                        </div>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </div>
    </div>
</asp:Content>

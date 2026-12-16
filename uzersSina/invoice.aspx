<%@ Page Title="فاکتور" Language="C#" MasterPageFile="~/uzersSina/master-pageUzer.master" AutoEventWireup="true" CodeFile="invoice.aspx.cs" Inherits="uzersSina_invoice" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" Runat="Server">
    <style>
        .inv-toolbar {
            max-width: 780px;
            margin: 0 auto 18px;
            background: #fff;
            border-radius: 14px;
            box-shadow: 0 4px 18px rgba(0,0,0,0.07);
            padding: 18px 20px;
        }
        .inv-toolbar h4 { margin: 0 0 6px; font-weight: 800; color: var(--text-dark); font-size: 16px; }
        .inv-toolbar .hint { font-size: 12.5px; color: var(--text-muted); margin-bottom: 12px; }
        .chip-label { font-size: 12px; font-weight: 700; color: var(--text-dark); margin: 10px 0 6px; }
        .chip-row { display: flex; flex-wrap: wrap; gap: 8px; }
        .inv-chip {
            border: 1px solid var(--main-color);
            background: var(--main-color);
            color: #fff;
            border-radius: 999px;
            padding: 5px 14px;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            transition: all .15s ease;
        }
        .inv-chip.off { background: #fff; color: var(--text-muted); border-color: #ddd; text-decoration: line-through; }
        .save-row { display: flex; gap: 10px; margin-top: 16px; padding-top: 14px; border-top: 2px solid #f5f5f5; flex-wrap: wrap; }
        .btn-save-img {
            border: none; border-radius: 999px; padding: 10px 24px; font-size: 13.5px; font-weight: 700;
            color: #fff; cursor: pointer;
            background: linear-gradient(135deg, var(--main-color), var(--secondary-color));
        }
        .btn-save-img.alt { background: #fff; color: var(--main-color); border: 1px solid var(--main-color); }
        .btn-save-img[disabled] { opacity: .6; cursor: wait; }

        .inv-scroll { max-width: 780px; margin: 0 auto 40px; overflow-x: auto; }
        #invoiceSheet {
            width: 760px;
            margin: 0 auto;
            background: #fff;
            padding: 34px 38px;
            border: 1px solid #e6e6e6;
            border-radius: 6px;
            direction: rtl;
            text-align: right;
            color: #1C2620;
        }
        .inv-head {
            display: flex; justify-content: space-between; align-items: flex-start;
            border-bottom: 3px solid var(--main-color); padding-bottom: 14px; margin-bottom: 18px;
        }
        .inv-shop { font-size: 24px; font-weight: 800; color: var(--main-color); }
        .inv-shop-phone { font-size: 12.5px; color: #6b6b6b; margin-top: 4px; }
        .inv-title { text-align: left; font-size: 20px; font-weight: 800; }
        .inv-meta { font-size: 12.5px; color: #444; line-height: 2; text-align: left; }
        .inv-info-grid { display: flex; flex-wrap: wrap; gap: 8px 30px; margin-bottom: 18px; font-size: 13.5px; }
        .inv-info-grid > div { min-width: 200px; }
        .inv-info-grid b { color: #6b6b6b; font-weight: 600; margin-left: 4px; }
        .inv-address { font-size: 13.5px; margin-bottom: 18px; line-height: 1.9; }
        .inv-address b { color: #6b6b6b; font-weight: 600; }
        table.inv-table { width: 100%; border-collapse: collapse; font-size: 13.5px; margin-bottom: 14px; }
        table.inv-table th { background: var(--main-color); color: #fff; padding: 9px 10px; text-align: right; font-weight: 700; }
        table.inv-table td { padding: 9px 10px; border-bottom: 1px solid #eee; }
        .inv-total {
            display: flex; justify-content: space-between; font-size: 17px; font-weight: 800;
            padding: 12px 14px; background: #f4faf7; border-radius: 8px; color: var(--main-color);
        }
        .inv-foot { margin-top: 22px; text-align: center; font-size: 12px; color: #8a8a8a; }
        .inv-hidden { display: none !important; }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" Runat="Server">
    <div class="container-fluid">

        <div class="inv-toolbar">
            <h4>فاکتور سفارش #<%: OrderIdText %></h4>
            <div class="hint">با کلیک روی هر دکمه، اون مورد از فاکتور حذف یا دوباره اضافه می‌شه. بعد از تنظیم، فاکتور رو ذخیره کن.</div>

            <div class="chip-label">اطلاعات فاکتور</div>
            <div class="chip-row" id="chipsFields"></div>

            <div class="chip-label">کالاها</div>
            <div class="chip-row" id="chipsItems"></div>

            <div class="save-row">
                <button type="button" class="btn-save-img" id="btnPng">ذخیره به‌صورت PNG</button>
                <button type="button" class="btn-save-img alt" id="btnJpg">ذخیره به‌صورت JPG</button>
                <a href="~/uzersSina/myOrders.aspx" runat="server" class="btn-user-outline" style="padding:9px 20px;">سفارش‌های من</a>
            </div>
        </div>

        <div class="inv-scroll">
            <div id="invoiceSheet">
                <div class="inv-head">
                    <div>
                        <div class="inv-shop" data-field="shop" data-label="نام فروشگاه"><%: ShopName %></div>
                        <div class="inv-shop-phone" data-field="shopphone" data-label="تلفن فروشگاه"><%: ShopPhone %></div>
                    </div>
                    <div>
                        <div class="inv-title">فاکتور فروش</div>
                        <div class="inv-meta">
                            <div data-field="invno" data-label="شماره فاکتور">شماره فاکتور: <%: OrderIdText %></div>
                            <div data-field="date" data-label="تاریخ">تاریخ: <%: PaymentDateText %></div>
                            <div data-field="refid" data-label="کد پیگیری">کد پیگیری: <%: RefIdText %></div>
                        </div>
                    </div>
                </div>

                <div class="inv-info-grid">
                    <div data-field="buyer" data-label="نام خریدار"><b>خریدار:</b> <%: BuyerName %></div>
                    <div data-field="natcode" data-label="کد ملی"><b>کد ملی:</b> <%: NationalCodeText %></div>
                    <div data-field="mobile" data-label="شماره موبایل"><b>موبایل:</b> <%: MobileText %></div>
                </div>

                <div class="inv-address" data-field="address" data-label="آدرس ارسال">
                    <b>آدرس ارسال:</b> <%: AddressText %>
                </div>

                <table class="inv-table">
                    <thead>
                        <tr>
                            <th data-field="col-row" data-label="ستون ردیف">#</th>
                            <th>کالا</th>
                            <th data-field="col-qty" data-label="ستون تعداد">تعداد</th>
                            <th data-field="col-unit" data-label="ستون قیمت واحد">قیمت واحد (تومان)</th>
                            <th data-field="col-line" data-label="ستون جمع ردیف">جمع (تومان)</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="RepeaterInvoiceItems" runat="server">
                            <ItemTemplate>
                                <tr data-item="<%# Container.ItemIndex %>" data-label="<%#: Eval("ProductName") %>">
                                    <td data-field="col-row"><%# Container.ItemIndex + 1 %></td>
                                    <td><%#: Eval("ProductName") %></td>
                                    <td data-field="col-qty"><%#: Eval("Quantity") %></td>
                                    <td data-field="col-unit"><%#: Convert.ToDecimal(Eval("UnitPrice")).ToString("N0") %></td>
                                    <td data-field="col-line"><%#: Convert.ToDecimal(Eval("LineTotal")).ToString("N0") %></td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                    </tbody>
                </table>

                <div class="inv-total" data-field="total" data-label="جمع کل">
                    <span>مبلغ پرداخت‌شده</span>
                    <span><%: TotalText %> تومان</span>
                </div>

                <div class="inv-foot" data-field="thanks" data-label="پیام تشکر">از خرید شما سپاسگزاریم</div>
            </div>
        </div>
    </div>

    <script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
    <script>
        (function () {
            var sheet = document.getElementById("invoiceSheet");

            function makeChip(container, label, onToggle) {
                var b = document.createElement("button");
                b.type = "button";
                b.className = "inv-chip";
                b.textContent = label;
                b.addEventListener("click", function () {
                    var off = b.classList.toggle("off");
                    onToggle(off);
                });
                container.appendChild(b);
            }

            // گروه‌های اطلاعاتی (چند المان می‌تونن یک کلید مشترک داشته باشن، مثل ستون‌های جدول)
            var seen = {};
            var chipsFields = document.getElementById("chipsFields");
            sheet.querySelectorAll("[data-field]").forEach(function (el) {
                var key = el.getAttribute("data-field");
                if (seen[key]) return;
                seen[key] = true;
                makeChip(chipsFields, el.getAttribute("data-label") || key, function (off) {
                    sheet.querySelectorAll('[data-field="' + key + '"]').forEach(function (x) {
                        x.classList.toggle("inv-hidden", off);
                    });
                });
            });

            // ردیف هر کالا
            var chipsItems = document.getElementById("chipsItems");
            sheet.querySelectorAll("tr[data-item]").forEach(function (row) {
                makeChip(chipsItems, row.getAttribute("data-label"), function (off) {
                    row.classList.toggle("inv-hidden", off);
                });
            });

            function save(type) {
                var btns = [document.getElementById("btnPng"), document.getElementById("btnJpg")];
                btns.forEach(function (b) { b.disabled = true; });
                html2canvas(sheet, { scale: 2, backgroundColor: "#ffffff", scrollX: 0, scrollY: -window.scrollY })
                    .then(function (canvas) {
                        var mime = type === "jpg" ? "image/jpeg" : "image/png";
                        var url = canvas.toDataURL(mime, 0.95);
                        var a = document.createElement("a");
                        a.href = url;
                        a.download = "invoice-<%: OrderIdText %>." + type;
                        document.body.appendChild(a);
                        a.click();
                        document.body.removeChild(a);
                    })
                    .catch(function () { alert("ذخیره‌ی تصویر با مشکل مواجه شد. دوباره امتحان کن."); })
                    .then(function () { btns.forEach(function (b) { b.disabled = false; }); });
            }

            document.getElementById("btnPng").addEventListener("click", function () { save("png"); });
            document.getElementById("btnJpg").addEventListener("click", function () { save("jpg"); });
        })();
    </script>
</asp:Content>

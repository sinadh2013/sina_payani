<%@ Page Title="" Language="C#" MasterPageFile="~/admin/adminMaster.master" AutoEventWireup="true" CodeFile="bannersAdmin.aspx.cs" Inherits="admin_bannersAdmin" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="Server">
    <style>
        .page-card {
            background: #fff;
            border-radius: 12px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.07);
            padding: 25px;
            margin: 25px 15px;
        }

        .page-card-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
            padding-bottom: 15px;
            border-bottom: 2px solid #f5f5f5;
        }

            .page-card-header h3 {
                margin: 0;
                color: #222;
                font-weight: 700;
            }

        .size-hint {
            font-size: 12px;
            color: #a67c00;
            background: #fff8dc;
            border: 1px solid #ffe58a;
            padding: 8px 14px;
            border-radius: 8px;
            margin-bottom: 18px;
            display: inline-block;
        }

        .add-banner-form {
            display: flex;
            flex-wrap: wrap;
            gap: 12px;
            align-items: center;
            margin-bottom: 20px;
            padding: 18px;
            background-color: #fafafa;
            border-radius: 10px;
        }

            .add-banner-form input[type="text"] {
                padding: 8px 12px;
                border: 1px solid #ddd;
                border-radius: 6px;
            }

        .btn-add-row {
            background-color: #D4AF37 !important;
            color: #222 !important;
            border: none !important;
            font-weight: 600 !important;
            padding: 8px 22px !important;
            border-radius: 25px !important;
        }

            .btn-add-row:hover {
                background-color: #222 !important;
                color: #D4AF37 !important;
            }

        .msg-box {
            padding: 10px 15px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 15px;
        }

        .msg-success {
            background-color: #e6f7ec;
            color: #28a745;
        }

        .msg-error {
            background-color: #fdecea;
            color: #d9534f;
        }

        .banner-thumb {
            width: 160px;
            height: 53px;
            object-fit: cover;
            border-radius: 6px;
            border: 1px solid #eee;
        }

        .table-responsive {
            border-radius: 10px;
            overflow-x: auto;
            border: 1px solid #f0f0f0;
        }

        .grid-cool {
            margin-bottom: 0;
            white-space: nowrap;
        }

            .grid-cool th {
                background-color: #222 !important;
                color: #D4AF37 !important;
                font-weight: 600 !important;
                border: none !important;
                padding: 14px 15px !important;
            }

            .grid-cool td {
                padding: 12px 15px !important;
                vertical-align: middle !important;
                border-color: #f5f5f5 !important;
            }

            .grid-cool tbody tr:hover {
                background-color: #fffbea !important;
            }

            .grid-cool .alt-row {
                background-color: #fafafa;
            }

        .btn-edit, .btn-delete, .btn-update, .btn-cancel {
            display: inline-block;
            padding: 4px 14px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
            margin: 2px;
            border: 1px solid transparent;
            cursor: pointer;
        }

        .btn-edit {
            background-color: #D4AF37;
            color: #222;
        }

        .btn-delete {
            background-color: #fff;
            color: #d9534f;
            border-color: #d9534f;
        }

        .btn-update {
            background-color: #222;
            color: #D4AF37;
        }

        .btn-cancel {
            background-color: #f0f0f0;
            color: #555;
        }

        .ext-error-msg {
            font-size: 12px;
            color: #d9534f;
            font-weight: 700;
            display: none;
        }

        /* ===== پیش‌نمایش عکس برش‌خورده که هنوز آپلود نشده ===== */
        .cropped-ready-badge {
            font-size: 12px;
            color: #28a745;
            font-weight: 700;
            display: none;
            align-items: center;
            gap: 8px;
        }

            .cropped-ready-badge img {
                width: 80px;
                height: 27px;
                object-fit: cover;
                border-radius: 4px;
                border: 1px solid #ddd;
            }

        /* ===== مودال برش با نسبت ثابت ===== */
        .crop-modal-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.65);
            z-index: 9999;
            display: none;
            align-items: center;
            justify-content: center;
        }

        .crop-modal-box {
            background: #fff;
            border-radius: 14px;
            padding: 22px;
            width: 700px;
            max-width: 95vw;
            max-height: 92vh;
            overflow: auto;
            box-shadow: 0 10px 40px rgba(0,0,0,0.3);
        }

            .crop-modal-box h4 {
                margin: 0 0 6px;
                color: #222;
                font-weight: 800;
            }

            .crop-modal-box p.crop-hint {
                font-size: 12.5px;
                color: #888;
                margin: 0 0 15px;
            }

        .crop-image-wrapper {
            position: relative;
            width: 100%;
            display: flex;
            justify-content: center;
            background: #f5f5f5;
            border-radius: 10px;
            overflow: hidden;
            user-select: none;
        }

            .crop-image-wrapper img {
                max-width: 100%;
                display: block;
                pointer-events: none;
            }

        .crop-box {
            position: absolute;
            border: 2px dashed #D4AF37;
            box-shadow: 0 0 0 2000px rgba(0,0,0,0.45);
            cursor: move;
            box-sizing: border-box;
        }

        .crop-box-handle {
            position: absolute;
            width: 14px;
            height: 14px;
            background: #D4AF37;
            border: 2px solid #222;
            border-radius: 50%;
        }

            .crop-box-handle.nw {
                top: -8px;
                left: -8px;
                cursor: nwse-resize;
            }

            .crop-box-handle.ne {
                top: -8px;
                right: -8px;
                cursor: nesw-resize;
            }

            .crop-box-handle.sw {
                bottom: -8px;
                left: -8px;
                cursor: nesw-resize;
            }

            .crop-box-handle.se {
                bottom: -8px;
                right: -8px;
                cursor: nwse-resize;
            }

        .crop-modal-buttons {
            display: flex;
            gap: 10px;
            margin-top: 18px;
            justify-content: flex-end;
        }

        .btn-confirm-crop {
            background: #D4AF37;
            color: #222;
            border: none;
            padding: 8px 22px;
            border-radius: 20px;
            font-weight: 700;
            font-size: 13px;
            cursor: pointer;
        }

        .btn-cancel-crop {
            background: #f0f0f0;
            color: #555;
            border: none;
            padding: 8px 22px;
            border-radius: 20px;
            font-weight: 700;
            font-size: 13px;
            cursor: pointer;
        }
    </style>
    <script type="text/javascript">
        var REQUIRED_W = 1200;
        var REQUIRED_H = 400;
        var RATIO = REQUIRED_W / REQUIRED_H; // 3
        var ALLOWED_EXTENSIONS = ['jpg', 'jpeg', 'png', 'webp'];

        var croppedDataUrl = null; // خروجی نهایی برش (base64) که قبل از ارسال فرم توش می‌ذاریم

        var overlay, wrapper, cropImg, cropBoxEl;
        var box = { x: 0, y: 0, w: 0, h: 0 };
        var dragMode = null, dragStart = { x: 0, y: 0 }, boxStart = { x: 0, y: 0, w: 0, h: 0 };
        var minSize = 60;

        function clamp(v, min, max) { return Math.max(min, Math.min(v, max)); }

        function getFileExtension(fileName) {
            var parts = fileName.split('.');
            return parts.length > 1 ? parts.pop().toLowerCase() : '';
        }

        function initCropUi() {
            overlay = document.getElementById('cropOverlay');
            wrapper = document.getElementById('cropWrapper');
            cropImg = document.getElementById('cropTargetImg');

            document.getElementById('btnCancelCrop').addEventListener('click', closeCropModal);
            document.getElementById('btnConfirmCrop').addEventListener('click', confirmCrop);

            document.addEventListener('mousemove', onDragMove);
            document.addEventListener('mouseup', function () { dragMode = null; });
        }

        function validateBannerSize(input) {
            var msgSpan = document.getElementById('clientSizeMsg');
            var badge = document.getElementById('croppedReadyBadge');
            var errSpan = document.getElementById('extErrorMsg');
            croppedDataUrl = null;
            badge.style.display = 'none';
            errSpan.style.display = 'none';
            msgSpan.textContent = '';
            document.getElementById('HiddenFieldCroppedImageData').value = '';

            if (!input.files || !input.files[0]) return;

            var file = input.files[0];

            var ext = getFileExtension(file.name);
            if (ALLOWED_EXTENSIONS.indexOf(ext) === -1) {
                errSpan.textContent = 'فقط فایل با پسوند ' + ALLOWED_EXTENSIONS.join('، ') + ' مجاز است.';
                errSpan.style.display = 'block';
                input.value = '';
                return;
            }

            var reader = new FileReader();

            reader.onload = function (e) {
                var img = new Image();
                img.onload = function () {
                    if (img.width === REQUIRED_W && img.height === REQUIRED_H) {
                        msgSpan.textContent = 'سایز تصویر تایید شد ✔';
                        msgSpan.style.color = '#28a745';
                    } else {
                        msgSpan.textContent = 'سایز درست نیست (' + img.width + '×' + img.height + '). می‌تونی برش بزنی ↓';
                        msgSpan.style.color = '#d9534f';
                        openCropModal(e.target.result, img.width, img.height);
                    }
                };
                img.src = e.target.result;
            };
            reader.readAsDataURL(file);
        }

        function openCropModal(dataUrl, naturalW, naturalH) {
            cropImg.onload = function () {
                overlay.style.display = 'flex';
                buildCropBox();
            };
            cropImg.src = dataUrl;
        }

        function buildCropBox() {
            if (cropBoxEl) cropBoxEl.remove();

            var dispW = cropImg.clientWidth;
            var dispH = cropImg.clientHeight;

            var w = dispW;
            var h = w / RATIO;
            if (h > dispH) { h = dispH; w = h * RATIO; }

            box.w = w;
            box.h = h;
            box.x = (dispW - w) / 2;
            box.y = (dispH - h) / 2;

            cropBoxEl = document.createElement('div');
            cropBoxEl.className = 'crop-box';
            cropBoxEl.innerHTML =
                '<div class="crop-box-handle nw"></div><div class="crop-box-handle ne"></div>' +
                '<div class="crop-box-handle sw"></div><div class="crop-box-handle se"></div>';
            wrapper.appendChild(cropBoxEl);
            renderBox();

            cropBoxEl.addEventListener('mousedown', function (e) {
                dragMode = e.target.classList.contains('crop-box-handle') ? e.target.classList[1] : 'move';
                dragStart.x = e.clientX; dragStart.y = e.clientY;
                boxStart.x = box.x; boxStart.y = box.y; boxStart.w = box.w; boxStart.h = box.h;
                e.preventDefault();
            });
        }

        function renderBox() {
            cropBoxEl.style.left = box.x + 'px';
            cropBoxEl.style.top = box.y + 'px';
            cropBoxEl.style.width = box.w + 'px';
            cropBoxEl.style.height = box.h + 'px';
        }

        function onDragMove(e) {
            if (!dragMode || !cropBoxEl) return;

            var dx = e.clientX - dragStart.x;
            var dy = e.clientY - dragStart.y;
            var maxW = cropImg.clientWidth;
            var maxH = cropImg.clientHeight;

            if (dragMode === 'move') {
                box.x = clamp(boxStart.x + dx, 0, maxW - box.w);
                box.y = clamp(boxStart.y + dy, 0, maxH - box.h);
            } else {
                var newW, newH, newX, newY;

                if (dragMode === 'se') {
                    newW = clamp(boxStart.w + dx, minSize, maxW - boxStart.x);
                    newH = newW / RATIO;
                    if (boxStart.y + newH > maxH) { newH = maxH - boxStart.y; newW = newH * RATIO; }
                    box.x = boxStart.x; box.y = boxStart.y; box.w = newW; box.h = newH;
                } else if (dragMode === 'ne') {
                    newW = clamp(boxStart.w + dx, minSize, maxW - boxStart.x);
                    newH = newW / RATIO;
                    newY = boxStart.y + (boxStart.h - newH);
                    if (newY < 0) { newH = boxStart.y + boxStart.h; newW = newH * RATIO; newY = 0; }
                    box.x = boxStart.x; box.y = newY; box.w = newW; box.h = newH;
                } else if (dragMode === 'sw') {
                    newW = clamp(boxStart.w - dx, minSize, boxStart.x + boxStart.w);
                    newH = newW / RATIO;
                    newX = boxStart.x + (boxStart.w - newW);
                    if (boxStart.y + newH > maxH) { newH = maxH - boxStart.y; newW = newH * RATIO; newX = boxStart.x + boxStart.w - newW; }
                    box.x = newX; box.y = boxStart.y; box.w = newW; box.h = newH;
                } else if (dragMode === 'nw') {
                    newW = clamp(boxStart.w - dx, minSize, boxStart.x + boxStart.w);
                    newH = newW / RATIO;
                    newX = boxStart.x + (boxStart.w - newW);
                    newY = boxStart.y + (boxStart.h - newH);
                    if (newY < 0) { newH = boxStart.y + boxStart.h; newW = newH * RATIO; newY = 0; newX = boxStart.x + boxStart.w - newW; }
                    box.x = newX; box.y = newY; box.w = newW; box.h = newH;
                }
            }
            renderBox();
        }

        function confirmCrop() {
            var scale = cropImg.naturalWidth / cropImg.clientWidth;

            var sx = Math.round(box.x * scale);
            var sy = Math.round(box.y * scale);
            var sw = Math.round(box.w * scale);
            var sh = Math.round(box.h * scale);

            var canvas = document.createElement('canvas');
            canvas.width = REQUIRED_W;
            canvas.height = REQUIRED_H;
            var ctx = canvas.getContext('2d');
            ctx.drawImage(cropImg, sx, sy, sw, sh, 0, 0, REQUIRED_W, REQUIRED_H);

            croppedDataUrl = canvas.toDataURL('image/png');

            document.getElementById('HiddenFieldCroppedImageData').value = croppedDataUrl;

            var badge = document.getElementById('croppedReadyBadge');
            badge.querySelector('img').src = croppedDataUrl;
            badge.style.display = 'flex';

            var msgSpan = document.getElementById('clientSizeMsg');
            msgSpan.textContent = 'برش انجام شد، آماده‌ی افزودن (1200×400) ✔';
            msgSpan.style.color = '#28a745';

            closeCropModal();
        }

        function closeCropModal() {
            overlay.style.display = 'none';
            if (cropBoxEl) { cropBoxEl.remove(); cropBoxEl = null; }
        }

        document.addEventListener('DOMContentLoaded', initCropUi);
    </script>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="ContentPlaceHolder1" runat="Server">
    <div class="container-fluid">
        <div class="page-card">
            <div class="page-card-header">
                <h3>مدیریت بنرهای صفحه‌ی اصلی</h3>
            </div>

            <div class="size-hint">⚠ سایز مجاز بنر دقیقاً <b>1200 × 400</b> پیکسل است. پسوند مجاز: JPG، JPEG، PNG، WEBP. اگه سایز عکست فرق داشته باشه، خودکار پنجره‌ی برش باز می‌شه.</div>

            <asp:Label ID="LabelMsg" runat="server" CssClass="msg-box" Visible="false"></asp:Label>

            <div class="add-banner-form">
                <asp:FileUpload ID="FileUploadBanner" runat="server" accept=".jpg,.jpeg,.png,.webp" onchange="validateBannerSize(this);" />
                <span id="clientSizeMsg" style="font-size: 12px;"></span>
                <span id="extErrorMsg" class="ext-error-msg"></span>

                <span id="croppedReadyBadge" class="cropped-ready-badge">
                    <img src="" alt="" />
                    آماده‌ی افزودن
                </span>

                <asp:HiddenField ID="HiddenFieldCroppedImageData" runat="server" ClientIDMode="Static" />

                <asp:TextBox ID="TextBoxLinkUrl" runat="server" placeholder="لینک مقصد (اختیاری)" Style="min-width: 220px;"></asp:TextBox>
                <asp:TextBox ID="TextBoxOrder" runat="server" placeholder="ترتیب نمایش" Style="width: 110px;"></asp:TextBox>
                <asp:Button ID="ButtonAddBanner" runat="server" CssClass="btn btn-add-row" Text="+ افزودن بنر" OnClick="ButtonAddBanner_Click" />
            </div>

            <asp:SqlDataSource ID="SqlDataSourceBanners" runat="server"
                ConnectionString="<%$ ConnectionStrings:sian_payaniConnectionString2 %>"
                SelectCommand="SELECT * FROM [Banners] ORDER BY [DisplayOrder]"
                UpdateCommand="UPDATE [Banners] SET [LinkUrl] = @LinkUrl, [DisplayOrder] = @DisplayOrder, [IsActive] = @IsActive WHERE [BannerId] = @BannerId"
                DeleteCommand="DELETE FROM [Banners] WHERE [BannerId] = @BannerId"
                InsertCommand="INSERT INTO [Banners] ([ImageFileName], [LinkUrl], [DisplayOrder]) VALUES (@ImageFileName, @LinkUrl, @DisplayOrder)">
                <UpdateParameters>
                    <asp:Parameter Name="LinkUrl" Type="String" />
                    <asp:Parameter Name="DisplayOrder" Type="Int32" />
                    <asp:Parameter Name="IsActive" Type="Boolean" />
                    <asp:Parameter Name="BannerId" Type="Int32" />
                </UpdateParameters>
                <DeleteParameters>
                    <asp:Parameter Name="BannerId" Type="Int32" />
                </DeleteParameters>
                <InsertParameters>
                    <asp:Parameter Name="ImageFileName" Type="String" />
                    <asp:Parameter Name="LinkUrl" Type="String" />
                    <asp:Parameter Name="DisplayOrder" Type="Int32" />
                </InsertParameters>
            </asp:SqlDataSource>

            <div class="table-responsive">
                <asp:GridView ID="GridViewBanners" CssClass="table table-hover grid-cool" runat="server"
                    AutoGenerateColumns="False" DataKeyNames="BannerId"
                    DataSourceID="SqlDataSourceBanners"
                    AlternateRowStyle-CssClass="alt-row"
                    GridLines="None"
                    OnRowDeleting="GridViewBanners_RowDeleting">
                    <Columns>
                        <asp:TemplateField ShowHeader="False">
                            <EditItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn-update" CommandName="Update" Text="ذخیره"></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn-cancel" CausesValidation="False" CommandName="Cancel" Text="انصراف"></asp:LinkButton>
                            </EditItemTemplate>
                            <ItemTemplate>
                                <asp:LinkButton runat="server" CssClass="btn-edit" CausesValidation="False" CommandName="Edit" Text="ویرایش"></asp:LinkButton>
                                <asp:LinkButton runat="server" CssClass="btn-delete" CausesValidation="False" CommandName="Delete" Text="حذف" OnClientClick="return confirm('این بنر حذف شود؟');"></asp:LinkButton>
                                <asp:Label ID="LabelImageFileNameHidden" runat="server" Text='<%# Eval("ImageFileName") %>' Visible="false"></asp:Label>
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="پیش‌نمایش">
                            <ItemTemplate>
                                <img class="banner-thumb" src='<%# ResolveUrl("~/images/banners/" + Eval("ImageFileName")) %>' alt="" />
                            </ItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="لینک مقصد">
                            <ItemTemplate><%# Eval("LinkUrl") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox runat="server" ID="TextBoxEditLink" Text='<%# Bind("LinkUrl") %>'></asp:TextBox>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:TemplateField HeaderText="ترتیب">
                            <ItemTemplate><%# Eval("DisplayOrder") %></ItemTemplate>
                            <EditItemTemplate>
                                <asp:TextBox runat="server" ID="TextBoxEditOrder" Text='<%# Bind("DisplayOrder") %>' Style="width: 60px;"></asp:TextBox>
                            </EditItemTemplate>
                        </asp:TemplateField>

                        <asp:CheckBoxField DataField="IsActive" HeaderText="فعال" />
                    </Columns>
                </asp:GridView>
            </div>
        </div>
    </div>

    <!-- ===== مودال برش با نسبت ثابت 1200:400 ===== -->
    <div id="cropOverlay" class="crop-modal-overlay">
        <div class="crop-modal-box">
            <h4>برش تصویر بنر</h4>
            <p class="crop-hint">کادر طلایی رو جابه‌جا یا بزرگ/کوچیک کن؛ نسبتش قفله روی 1200×400 پس خروجی همیشه دقیقاً همون سایز می‌شه.</p>
            <div class="crop-image-wrapper" id="cropWrapper">
                <img id="cropTargetImg" src="" alt="" />
            </div>
            <div class="crop-modal-buttons">
                <button type="button" id="btnConfirmCrop" class="btn-confirm-crop">تایید برش</button>
                <button type="button" id="btnCancelCrop" class="btn-cancel-crop">انصراف</button>
            </div>
        </div>
    </div>
</asp:Content>
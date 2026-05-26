const nodemailer = require("nodemailer");

let transporter = null;

const getTransporter = () => {
  if (transporter) return transporter;
  if (process.env.SMTP_HOST && process.env.SMTP_USER && process.env.SMTP_PASS) {
    transporter = nodemailer.createTransport({
      host: process.env.SMTP_HOST,
      port: Number(process.env.SMTP_PORT) || 587,
      secure: false,
      auth: { user: process.env.SMTP_USER, pass: process.env.SMTP_PASS },
    });
  }
  return transporter;
};

const sendEmail = async ({ to, subject, html }) => {
  const t = getTransporter();
  if (!t) {
    console.log(`\n📧 [DEV EMAIL] To: ${to}\nSubject: ${subject}\n${html}\n`);
    return;
  }
  await t.sendMail({
    from: `"ClinicBook" <${process.env.SMTP_USER}>`,
    to,
    subject,
    html,
  });
};

const sendOtpEmail = async (to, otp, type = "verify") => {
  const isReset = type === "reset";
  const subject = isReset ? "Đặt lại mật khẩu ClinicBook" : "Xác thực email ClinicBook";
  const title = isReset ? "Đặt lại mật khẩu" : "Xác thực tài khoản";
  const desc = isReset
    ? "Bạn đã yêu cầu đặt lại mật khẩu. Sử dụng mã OTP bên dưới:"
    : "Cảm ơn bạn đã đăng ký. Sử dụng mã OTP bên dưới để xác thực email:";
  const note = isReset
    ? "Nếu bạn không yêu cầu đặt lại mật khẩu, hãy bỏ qua email này."
    : "Nếu bạn không đăng ký tài khoản, hãy bỏ qua email này.";

  const html = `
    <div style="font-family:sans-serif;max-width:480px;margin:auto;padding:32px 24px;border:1px solid #e5e7eb;border-radius:12px;">
      <div style="text-align:center;margin-bottom:24px;">
        <span style="font-size:22px;font-weight:700;color:#1B7EC2;">ClinicBook</span>
      </div>
      <h2 style="font-size:18px;color:#111827;margin-bottom:8px;">${title}</h2>
      <p style="color:#6b7280;margin-bottom:24px;">${desc}</p>
      <div style="background:#f0f9ff;border:1px solid #bae6fd;border-radius:8px;padding:20px;text-align:center;margin-bottom:24px;">
        <span style="font-size:36px;font-weight:800;letter-spacing:10px;color:#1B7EC2;">${otp}</span>
      </div>
      <p style="color:#6b7280;font-size:13px;margin-bottom:4px;">Mã OTP có hiệu lực trong <strong>10 phút</strong>.</p>
      <p style="color:#9ca3af;font-size:12px;">${note}</p>
    </div>
  `;

  await sendEmail({ to, subject, html });
};

const generateOtp = () =>
  String(Math.floor(100000 + Math.random() * 900000));

module.exports = { sendOtpEmail, generateOtp };

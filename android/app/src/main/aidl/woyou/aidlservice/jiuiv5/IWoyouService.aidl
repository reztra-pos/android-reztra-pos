package woyou.aidlservice.jiuiv5;

import woyou.aidlservice.jiuiv5.ICallback;
import android.graphics.Bitmap;

// Sunmi Inner Printer AIDL interface — method ORDER must match the service exactly.
// T2 ships with SDK v1 (Android 7.1.1). Only sendRAWData is called by this app.
interface IWoyouService {
    void updateFirmware();
    String getFirmwareStatus();
    String getServiceVersion();
    String getPrinterVersion();
    String getDeviceModel();
    String getPrinterPaper();
    void printerInit(ICallback callback);
    void printerSelfChecking(ICallback callback);
    String printerCheckStatus();
    void sendRAWData(in byte[] data, ICallback callback);
    void setAlignment(int alignment, ICallback callback);
    void setFontName(String typeface, ICallback callback);
    void setFontSize(float fontsize, ICallback callback);
    void printText(String text, ICallback callback);
    void printTextWithFont(String text, String typeface, float fontsize, ICallback callback);
    void printColumnsText(in String[] colsTextArr, in int[] colsWidthArr, in int[] colsAlign, ICallback callback);
    void printBitmap(in Bitmap bitmap, ICallback callback);
    void printBarCode(String data, int symbology, int height, int width, int textposition, ICallback callback);
    void printQRCode(String data, int modulesize, int errorlevel, ICallback callback);
    void printOriginalText(String text, ICallback callback);
    void commitPrinterBuffer();
    void enterPrinterBuffer(boolean clean);
    void exitPrinterBuffer(boolean commit);
    void printColumnsString(in String[] colsTextArr, in int[] colsWidthArr, in int[] colsAlign, ICallback callback);
    void lineWrap(int lines, ICallback callback);
    void sendRAWDataWithCallback(in byte[] data, ICallback callback);
    void setBeep(boolean beep, ICallback callback);
    void setVoice(boolean voice, ICallback callback);
    void rebootSystem();
    void controlLcd(int flag, ICallback callback);
    void sendTextToLcd(String text, int align, int fontSize, ICallback callback);
    void sendTextsToLcd(in String[] texts, in int[] aligns, in int[] fontSizes, ICallback callback);
    void sendPicToLcd(in Bitmap pic, ICallback callback);
    void showPriceToLcd(String price, ICallback callback);
    void printBitmapCustom(in Bitmap bitmap, int type, ICallback callback);
    boolean hasPrinter();
}

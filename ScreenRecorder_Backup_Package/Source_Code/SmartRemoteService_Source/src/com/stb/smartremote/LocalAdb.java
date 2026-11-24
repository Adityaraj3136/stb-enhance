package com.stb.smartremote;

import java.io.*;
import java.net.*;
import java.math.BigInteger;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.Arrays;

public class LocalAdb {
    public static final String RSA_N_HEX = "bc9442ade9d40336433216513298afdbf7dc1495648f26f3306ee00274626a73c6bdb5abca675a5051fca66218ba5cfa562e18257dcc0b09f627f934ba4dc92d10c9060039968669ed0e5546ac87b8a44edaff67a86e43f79be861720cc7fddc3bcd6c67a5ae1cd2d5aaa41b7d47e262d9f1fe414bca5795c60e5f34683b7c367a73a307c52981d5dcfa16d3e9134732dd9aea806ed323af066192d8d5f31503ea0c8187beb8a417a87cf855825dad60f03367ca2ffc9fcd127480ecb7f641e4fc600c5a51aba33f684283957aa63cdaf960fe25fcd2f28b3a3fc942832ac42057337592ac8a44fa76b761114e65b7607e1acb5fa3c90fe075c0de17dd360de7";
    public static final String RSA_D_HEX = "1b4444afe8d362f3819bc8664d2e8e9efba3b2c637180bc5b6071214c8c74225236362d5481ad190338a98742ea723b27eab838a483a2c8e702d2f775448d301d51f7be2a4710356659460f82b1224bc7d3a651b93dafdb0dbb62a00d7a0433088e516fb95952b4dc0df3f834a060ed1c4399d4dcbaba22661d0ca2b45b6f42a9cb478ea87d47b7b8357bc9b9999b4fc9ddb005d98698bc9b94c14e77fa67d24fc5283fdb35740349fee9a2340656f65f238d25ab6945727bb6ab4d247a929a3b951de75a46314ffb5f778e6238433d7e46a1abbd0140f14a9cfa6334c34430278e113f353c82e21887196a1486296d80cc439b904eb8ed637aa8680b25bab81";

    public static final byte[] ASN1_SHA1 = new byte[]{
        0x30, 0x21, 0x30, 0x09, 0x06, 0x05, 0x2b, 0x0e, 0x03, 0x02, 0x1a, 0x05, 0x00, 0x04, 0x14
    };

    public static final int A_CNXN = 0x4e584e43;
    public static final int A_AUTH = 0x48545541;
    public static final int A_OPEN = 0x4e45504f;
    public static final int A_OKAY = 0x59414b4f;
    public static final int A_WRTE = 0x45545257;
    public static final int A_CLSE = 0x45534c43;

    public static String execute(String cmd) throws Exception {
        Exception lastErr = null;
        for (int attempt = 0; attempt < 2; attempt++) {
            Socket s = null;
            boolean commandDispatched = false;
            try {
                s = new Socket();
                s.connect(new InetSocketAddress("127.0.0.1", 5555), 3000);
                s.setSoTimeout(15000);
                InputStream in = s.getInputStream();
                OutputStream out = s.getOutputStream();

                byte[] hostBanner = "host::SmartRemote\0".getBytes("UTF-8");
                sendMsg(out, A_CNXN, 0x01000000, 1024 * 1024, hostBanner);

                Msg m = recvMsg(in);
                if (m == null || m.cmd != A_AUTH) {
                    s.close();
                    throw new IOException("Expected AUTH packet, got " + (m == null ? "null" : m.cmd));
                }

                byte[] sig = signToken(m.data);
                sendMsg(out, A_AUTH, 2, 0, sig);

                m = recvMsg(in);
                if (m == null || m.cmd != A_CNXN) {
                    s.close();
                    throw new IOException("Authentication failed, got " + (m == null ? "null" : m.cmd));
                }

                int localId = 1;
                byte[] shellPayload = ("shell:" + cmd + "\0").getBytes("UTF-8");
                sendMsg(out, A_OPEN, localId, 0, shellPayload);
                commandDispatched = true;

                m = recvMsg(in);
                if (m == null || m.cmd != A_OKAY) {
                    s.close();
                    throw new IOException("Shell open failed, got " + (m == null ? "null" : m.cmd));
                }
                int remoteId = m.arg0;

                StringBuilder sb = new StringBuilder();
                while (true) {
                    m = recvMsg(in);
                    if (m == null || m.cmd == A_CLSE) break;
                    if (m.cmd == A_WRTE) {
                        sb.append(new String(m.data, "UTF-8"));
                        sendMsg(out, A_OKAY, localId, remoteId, new byte[0]);
                    }
                }
                s.close();
                return sb.toString().trim();
            } catch (Exception e) {
                lastErr = e;
                if (s != null) {
                    try { s.close(); } catch (Exception ignored) {}
                }
                if (commandDispatched) {
                    // Command was already dispatched to adbd; never retry to avoid duplicate execution
                    break;
                }
                try { Thread.sleep(300); } catch (Exception ignored) {}
            }
        }
        throw lastErr != null ? lastErr : new IOException("Local ADB execution failed");
    }

    private static void sendMsg(OutputStream out, int cmd, int arg0, int arg1, byte[] data) throws IOException {
        long crc = 0;
        for (byte b : data) {
            crc += (b & 0xFF);
        }
        crc = crc & 0xFFFFFFFFL;
        int magic = cmd ^ 0xFFFFFFFF;

        ByteBuffer bb = ByteBuffer.allocate(24 + data.length);
        bb.order(ByteOrder.LITTLE_ENDIAN);
        bb.putInt(cmd);
        bb.putInt(arg0);
        bb.putInt(arg1);
        bb.putInt(data.length);
        bb.putInt((int)crc);
        bb.putInt(magic);
        bb.put(data);

        out.write(bb.array());
        out.flush();
    }

    private static class Msg {
        int cmd, arg0, arg1, length;
        byte[] data;
    }

    private static Msg recvMsg(InputStream in) throws IOException {
        byte[] hdr = new byte[24];
        int read = 0;
        while (read < 24) {
            int r = in.read(hdr, read, 24 - read);
            if (r < 0) return null;
            read += r;
        }
        ByteBuffer bb = ByteBuffer.wrap(hdr).order(ByteOrder.LITTLE_ENDIAN);
        Msg m = new Msg();
        m.cmd = bb.getInt();
        m.arg0 = bb.getInt();
        m.arg1 = bb.getInt();
        m.length = bb.getInt();

        m.data = new byte[m.length];
        read = 0;
        while (read < m.length) {
            int r = in.read(m.data, read, m.length - read);
            if (r < 0) break;
            read += r;
        }
        return m;
    }

    private static byte[] signToken(byte[] token) {
        BigInteger n = new BigInteger(RSA_N_HEX, 16);
        BigInteger d = new BigInteger(RSA_D_HEX, 16);

        int modulusLen = 256;
        int padLen = modulusLen - 3 - ASN1_SHA1.length - token.length;
        byte[] em = new byte[modulusLen];
        em[0] = 0x00;
        em[1] = 0x01;
        for (int i = 0; i < padLen; i++) {
            em[2 + i] = (byte)0xFF;
        }
        em[2 + padLen] = 0x00;
        System.arraycopy(ASN1_SHA1, 0, em, 3 + padLen, ASN1_SHA1.length);
        System.arraycopy(token, 0, em, 3 + padLen + ASN1_SHA1.length, token.length);

        BigInteger emInt = new BigInteger(1, em);
        BigInteger sigInt = emInt.modPow(d, n);
        byte[] sig = sigInt.toByteArray();
        if (sig.length == modulusLen) {
            return sig;
        } else if (sig.length > modulusLen) {
            return Arrays.copyOfRange(sig, sig.length - modulusLen, sig.length);
        } else {
            byte[] padded = new byte[modulusLen];
            System.arraycopy(sig, 0, padded, modulusLen - sig.length, sig.length);
            return padded;
        }
    }
}

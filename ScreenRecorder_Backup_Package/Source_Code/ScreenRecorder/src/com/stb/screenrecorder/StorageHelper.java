package com.stb.screenrecorder;

import android.content.Context;
import android.os.Environment;
import android.os.StatFs;
import android.os.storage.StorageManager;
import android.os.storage.StorageVolume;
import android.util.Log;
import java.io.File;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

public class StorageHelper {
    private static final String TAG = "StorageHelper";

    public static class StorageTarget {
        public String id;
        public String label;
        public File rootDir;
        public File recordingsDir;
        public boolean isExternal;

        public StorageTarget(String id, String label, File rootDir, File recordingsDir, boolean isExternal) {
            this.id = id;
            this.label = label;
            this.rootDir = rootDir;
            this.recordingsDir = recordingsDir;
            this.isExternal = isExternal;
        }

        public long getFreeBytes() {
            try {
                StatFs stat = new StatFs(rootDir.getAbsolutePath());
                return stat.getAvailableBytes();
            } catch (Exception e) {
                return 0;
            }
        }

        public long getTotalBytes() {
            try {
                StatFs stat = new StatFs(rootDir.getAbsolutePath());
                return stat.getTotalBytes();
            } catch (Exception e) {
                return 0;
            }
        }
    }

    public static List<StorageTarget> getAvailableTargets(Context ctx) {
        List<StorageTarget> targets = new ArrayList<>();
        Set<String> addedPaths = new HashSet<>();

        // 1. Internal Storage (/sdcard/Recordings)
        File internalRoot = Environment.getExternalStorageDirectory();
        File internalRec = new File(internalRoot, "Recordings");
        targets.add(new StorageTarget(
            "internal",
            "Internal Storage (/sdcard)",
            internalRoot,
            internalRec,
            false
        ));
        addedPaths.add(internalRoot.getAbsolutePath());

        // 2. Query StorageManager for Removable Volumes (API 24+)
        try {
            StorageManager sm = (StorageManager) ctx.getSystemService(Context.STORAGE_SERVICE);
            if (sm != null) {
                List<StorageVolume> volumes = sm.getStorageVolumes();
                for (StorageVolume sv : volumes) {
                    if (sv.isRemovable()) {
                        File dir = sv.getDirectory();
                        if (dir != null && dir.exists() && !addedPaths.contains(dir.getAbsolutePath())) {
                            String uuid = sv.getUuid();
                            String desc = sv.getDescription(ctx);
                            if (desc == null || desc.isEmpty()) desc = "USB Drive (" + uuid + ")";
                            targets.add(new StorageTarget(
                                uuid != null ? uuid : dir.getName(),
                                desc,
                                dir,
                                new File(dir, "Recordings"),
                                true
                            ));
                            addedPaths.add(dir.getAbsolutePath());
                        }
                    }
                }
            }
        } catch (Throwable e) {
            Log.w(TAG, "StorageManager scan error: " + e.getMessage());
        }

        // 3. Inspect public volumes via LocalAdb (sm list-volumes public)
        try {
            String pubVols = LocalAdb.execute("sm list-volumes public");
            if (pubVols != null && !pubVols.isEmpty()) {
                String[] lines = pubVols.split("\\n");
                for (String line : lines) {
                    String[] parts = line.trim().split("\\s+");
                    if (parts.length >= 3 && "mounted".equalsIgnoreCase(parts[1])) {
                        String uuid = parts[2];
                        File usbDir = new File("/storage/" + uuid);
                        if (usbDir.exists() && !addedPaths.contains(usbDir.getAbsolutePath())) {
                            targets.add(new StorageTarget(
                                uuid,
                                "USB Drive (" + uuid + ")",
                                usbDir,
                                new File(usbDir, "Recordings"),
                                true
                            ));
                            addedPaths.add(usbDir.getAbsolutePath());
                        }
                    }
                }
            }
        } catch (Throwable e) {
            Log.w(TAG, "LocalAdb sm list-volumes scan error: " + e.getMessage());
        }

        return targets;
    }

    public static String formatBytes(long bytes) {
        if (bytes <= 0) return "0 MB";
        double giga = bytes / (1024.0 * 1024.0 * 1024.0);
        if (giga >= 1.0) {
            return String.format("%.1f GB", giga);
        }
        double mega = bytes / (1024.0 * 1024.0);
        return String.format("%.1f MB", mega);
    }
}

package com.stb.screenrecorder;

import java.io.File;

public class RecordingItem {
    public File file;
    public String name;
    public long sizeBytes;
    public long lastModified;

    public RecordingItem(File file) {
        this.file = file;
        this.name = file.getName();
        this.sizeBytes = file.length();
        this.lastModified = file.lastModified();
    }
}

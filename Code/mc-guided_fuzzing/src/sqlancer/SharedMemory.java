package sqlancer;

public class SharedMemory {
    static {
        System.loadLibrary("sharedmemory");
        cov_init();
    }

    public static native int cov_init();
    public static native int cov_clean();
    public static native int cov_examine();
    public static native int meta_cov_examine();
    public static native int meta_cov_store();
} 

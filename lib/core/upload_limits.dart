/// Largest file the member may pick, in MB. Mirrors the server intake limit (Backend/src/utils/prepareUpload.js).
const uploadMaxMb = 15;

/// Whether a picked file of [bytes] is over [uploadMaxMb].
bool overUploadLimit(int bytes) => bytes > uploadMaxMb * 1024 * 1024;

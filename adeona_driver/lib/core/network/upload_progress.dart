/// Called during a file upload with a value from 0.0 (start) to 1.0 (done).
/// Screens use it to show "Uploading 40%".
typedef UploadProgress = void Function(double progress);

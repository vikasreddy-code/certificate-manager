document.addEventListener('DOMContentLoaded', function() {
    console.log("CertManager Initialized");
    
    // Auto-dismiss alerts after 5 seconds to keep UI clean
    const alerts = document.querySelectorAll('.alert.alert-dismissible');
    if(alerts.length > 0) {
        setTimeout(() => {
            alerts.forEach(alert => {
                const bsAlert = new bootstrap.Alert(alert);
                bsAlert.close();
            });
        }, 5000);
    }
});

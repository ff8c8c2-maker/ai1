/**
 * Enhanced Error Handler Utility for Frontend CRUD Operations
 * Provides detailed error logging and debugging capabilities
 */

export interface ErrorDetails {
  message: string;
  statusCode?: number;
  endpoint?: string;
  method?: string;
  requestData?: any;
  timestamp: string;
  stackTrace?: string;
  componentName: string;
  operationType: 'CREATE' | 'READ' | 'UPDATE' | 'DELETE' | 'EXPORT';
}

export class ErrorHandler {
  
  /**
   * Handle HTTP errors with detailed logging
   */
  static handleError(
    error: any,
    componentName: string,
    operationType: 'CREATE' | 'READ' | 'UPDATE' | 'DELETE' | 'EXPORT',
    endpoint?: string,
    requestData?: any
  ): ErrorDetails {
    
    const errorDetails: ErrorDetails = {
      message: this.extractErrorMessage(error),
      statusCode: error.status,
      endpoint: endpoint,
      method: this.getHttpMethod(operationType),
      requestData: requestData,
      timestamp: new Date().toISOString(),
      stackTrace: error.error?.stack || error.stack,
      componentName: componentName,
      operationType: operationType
    };

    // Log to console with color coding
    this.logError(errorDetails);

    // Save to session storage for debugging
    this.saveErrorToStorage(errorDetails);

    return errorDetails;
  }

  /**
   * Extract user-friendly error message
   */
  private static extractErrorMessage(error: any): string {
    if (error.error?.message) {
      return error.error.message;
    }
    
    if (error.error?.errors) {
      // Validation errors
      const validationErrors = Object.values(error.error.errors).flat();
      return validationErrors.join(', ');
    }

    if (error.message) {
      return error.message;
    }

    // Status-based default messages
    switch (error.status) {
      case 0:
        return 'Không thể kết nối đến server. Vui lòng kiểm tra kết nối mạng.';
      case 400:
        return 'Dữ liệu không hợp lệ. Vui lòng kiểm tra lại thông tin.';
      case 401:
        return 'Phiên đăng nhập hết hạn. Vui lòng đăng nhập lại.';
      case 403:
        return 'Bạn không có quyền thực hiện thao tác này.';
      case 404:
        return 'Không tìm thấy dữ liệu yêu cầu.';
      case 500:
        return 'Lỗi server. Vui lòng thử lại sau.';
      default:
        return `Lỗi không xác định (${error.status || 'Unknown'})`;
    }
  }

  /**
   * Get HTTP method from operation type
   */
  private static getHttpMethod(operationType: string): string {
    const methodMap: { [key: string]: string } = {
      'CREATE': 'POST',
      'READ': 'GET',
      'UPDATE': 'PUT',
      'DELETE': 'DELETE'
    };
    return methodMap[operationType] || 'UNKNOWN';
  }

  /**
   * Log error with color coding and formatting
   */
  private static logError(errorDetails: ErrorDetails): void {
    const styles = {
      header: 'background: #e74c3c; color: white; padding: 4px 8px; border-radius: 3px; font-weight: bold;',
      info: 'color: #3498db; font-weight: bold;',
      error: 'color: #e74c3c;',
      data: 'color: #9b59b6;'
    };

    console.group(`%c❌ ERROR: ${errorDetails.operationType} Operation Failed`, styles.header);
    
    console.log('%c📍 Component:', styles.info, errorDetails.componentName);
    console.log('%c🔧 Operation:', styles.info, errorDetails.operationType);
    console.log('%c🌐 Endpoint:', styles.info, errorDetails.endpoint || 'N/A');
    console.log('%c📡 Method:', styles.info, errorDetails.method);
    console.log('%c📊 Status Code:', styles.info, errorDetails.statusCode || 'N/A');
    console.log('%c💬 Message:', styles.error, errorDetails.message);
    console.log('%c⏰ Timestamp:', styles.info, errorDetails.timestamp);
    
    if (errorDetails.requestData) {
      console.log('%c📦 Request Data:', styles.data);
      console.table(errorDetails.requestData);
    }
    
    if (errorDetails.stackTrace) {
      console.log('%c📚 Stack Trace:', styles.error);
      console.log(errorDetails.stackTrace);
    }
    
    console.groupEnd();

    // Add debugger breakpoint trigger
    if (this.isDebugMode()) {
      console.warn('🐛 Debug mode enabled - Breaking execution...');
      debugger; // This will pause execution in browser DevTools
    }
  }

  /**
   * Save error to session storage for later analysis
   */
  private static saveErrorToStorage(errorDetails: ErrorDetails): void {
    try {
      const key = `error_${Date.now()}_${errorDetails.componentName}`;
      sessionStorage.setItem(key, JSON.stringify(errorDetails));
      
      // Keep only last 10 errors
      const allKeys = Object.keys(sessionStorage).filter(k => k.startsWith('error_'));
      if (allKeys.length > 10) {
        allKeys.sort().slice(0, allKeys.length - 10).forEach(k => sessionStorage.removeItem(k));
      }
    } catch (e) {
      console.warn('Could not save error to storage:', e);
    }
  }

  /**
   * Check if debug mode is enabled
   */
  private static isDebugMode(): boolean {
    return localStorage.getItem('DEBUG_MODE') === 'true' || 
           sessionStorage.getItem('DEBUG_MODE') === 'true';
  }

  /**
   * Enable debug mode (will trigger debugger on errors)
   */
  static enableDebugMode(): void {
    localStorage.setItem('DEBUG_MODE', 'true');
    console.log('%c🐛 Debug Mode ENABLED - Errors will trigger debugger breakpoints', 
                'background: #f39c12; color: white; padding: 4px 8px; border-radius: 3px; font-weight: bold;');
  }

  /**
   * Disable debug mode
   */
  static disableDebugMode(): void {
    localStorage.removeItem('DEBUG_MODE');
    sessionStorage.removeItem('DEBUG_MODE');
    console.log('%c✅ Debug Mode DISABLED', 
                'background: #27ae60; color: white; padding: 4px 8px; border-radius: 3px; font-weight: bold;');
  }

  /**
   * Get all stored errors
   */
  static getStoredErrors(): ErrorDetails[] {
    const errors: ErrorDetails[] = [];
    Object.keys(sessionStorage)
      .filter(k => k.startsWith('error_'))
      .forEach(k => {
        try {
          errors.push(JSON.parse(sessionStorage.getItem(k)!));
        } catch (e) {
          // Skip invalid entries
        }
      });
    return errors.sort((a, b) => b.timestamp.localeCompare(a.timestamp));
  }

  /**
   * Clear all stored errors
   */
  static clearStoredErrors(): void {
    Object.keys(sessionStorage)
      .filter(k => k.startsWith('error_'))
      .forEach(k => sessionStorage.removeItem(k));
    console.log('🗑️ All stored errors cleared');
  }

  /**
   * Log success operation
   */
  static logSuccess(
    componentName: string,
    operationType: 'CREATE' | 'READ' | 'UPDATE' | 'DELETE' | 'EXPORT',
    message: string,
    data?: any
  ): void {
    const styles = {
      header: 'background: #27ae60; color: white; padding: 4px 8px; border-radius: 3px; font-weight: bold;'
    };

    console.log(
      `%c✅ SUCCESS: ${operationType} - ${componentName}`,
      styles.header,
      message,
      data ? data : ''
    );
  }
}

// Export utility functions for console usage
(window as any).enableDebug = () => ErrorHandler.enableDebugMode();
(window as any).disableDebug = () => ErrorHandler.disableDebugMode();
(window as any).getErrors = () => ErrorHandler.getStoredErrors();
(window as any).clearErrors = () => ErrorHandler.clearStoredErrors();

console.log('%c🛠️ Debug Utilities Available:', 'color: #3498db; font-weight: bold;');
console.log('  enableDebug()  - Enable debug mode (errors trigger breakpoints)');
console.log('  disableDebug() - Disable debug mode');
console.log('  getErrors()    - Get all stored errors');
console.log('  clearErrors()  - Clear stored errors');

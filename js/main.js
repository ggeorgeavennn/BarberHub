// ============================================
// LOADING STATE UTILITIES
// ============================================

/**
 * Show loading state on a button
 * @param {HTMLElement} button - The button element
 * @param {string} loadingText - Text to display while loading (default: "Loading...")
 */
function showButtonLoading(button, loadingText = 'Loading...') {
  if (!button) return;
  
  button.disabled = true;
  button.dataset.originalText = button.textContent;
  button.dataset.originalHtml = button.innerHTML;
  button.classList.add('btn-loading');
  
  // Add spinner and text
  button.innerHTML = `<span class="btn-spinner"></span> ${loadingText}`;
}

/**
 * Hide loading state on a button
 * @param {HTMLElement} button - The button element
 */
function hideButtonLoading(button) {
  if (!button) return;
  
  button.disabled = false;
  button.classList.remove('btn-loading');
  
  // Restore original content
  if (button.dataset.originalHtml) {
    button.innerHTML = button.dataset.originalHtml;
    delete button.dataset.originalHtml;
  } else if (button.dataset.originalText) {
    button.textContent = button.dataset.originalText;
    delete button.dataset.originalText;
  }
}

/**
 * Show global loading overlay
 * @param {string} message - Loading message (default: "Processing...")
 */
function showGlobalLoading(message = 'Processing...') {
  let overlay = document.getElementById('globalLoadingOverlay');
  
  if (!overlay) {
    overlay = document.createElement('div');
    overlay.id = 'globalLoadingOverlay';
    overlay.className = 'loading-overlay';
    overlay.innerHTML = `
      <div class="loading-spinner-container">
        <div class="loading-spinner"></div>
        <p class="loading-message">${message}</p>
      </div>
    `;
    document.body.appendChild(overlay);
  } else {
    overlay.querySelector('.loading-message').textContent = message;
  }
  
  overlay.style.display = 'flex';
}

/**
 * Hide global loading overlay
 */
function hideGlobalLoading() {
  const overlay = document.getElementById('globalLoadingOverlay');
  if (overlay) {
    overlay.style.display = 'none';
  }
}

/**
 * Execute async function with button loading state
 * @param {HTMLElement} button - The button element
 * @param {Function} asyncFn - Async function to execute
 * @param {string} loadingText - Text to display while loading
 */
async function executeWithButtonLoading(button, asyncFn, loadingText = 'Loading...') {
  showButtonLoading(button, loadingText);
  try {
    await asyncFn();
  } finally {
    hideButtonLoading(button);
  }
}

/**
 * Execute async function with global loading overlay
 * @param {Function} asyncFn - Async function to execute
 * @param {string} message - Loading message
 */
async function executeWithGlobalLoading(asyncFn, message = 'Processing...') {
  showGlobalLoading(message);
  try {
    await asyncFn();
  } finally {
    hideGlobalLoading();
  }
}

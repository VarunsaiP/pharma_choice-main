async function safeJsonFetch(url, options = {}) {
    const headers = new Headers(options.headers || {});
    headers.set('X-Requested-With', 'XMLHttpRequest');
    if (!headers.has('Accept')) {
        headers.set('Accept', 'application/json');
    }

    const response = await fetch(url, {
        ...options,
        headers,
        credentials: 'same-origin'
    });

    const contentType = response.headers.get('content-type') || '';

    if (response.status === 401) {
        let payload = {};
        if (contentType.includes('application/json')) {
            payload = await response.json();
        }

        if (payload.redirect_url) {
            window.location.href = payload.redirect_url;
        }

        throw new Error(payload.message || 'Your session expired. Please login again.');
    }

    if (!contentType.includes('application/json')) {
        if (response.redirected && response.url) {
            window.location.href = response.url;
        }
        throw new Error('Unexpected server response.');
    }

    const payload = await response.json();

    if (!response.ok) {
        if (payload.redirect_url) {
            window.location.href = payload.redirect_url;
        }
        throw new Error(payload.message || 'Request failed.');
    }

    return payload;
}

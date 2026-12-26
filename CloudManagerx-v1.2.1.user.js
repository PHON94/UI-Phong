// ==UserScript==
// @name         UGPhone LocalStorage Extractor
// @namespace    http://tampermonkey.net/
// @version      1.0
// @description  Trích xuất toàn bộ localStorage của trang UGPhone
// @match        https://*.ugphone.com/*
// @grant        none
// ==/UserScript==

(function () {
    'use strict';

    function extractLocalStorage() {
        const data = {};
        for (let i = 0; i < localStorage.length; i++) {
            const key = localStorage.key(i);
            data[key] = localStorage.getItem(key);
        }
        return data;
    }

    function showPanel(data) {
        const json = JSON.stringify(data, null, 2);

        const btn = document.createElement('button');
        btn.textContent = '📋 Copy localStorage';
        btn.style.cssText = `
            position: fixed; top: 10px; right: 10px; z-index: 999999;
            padding: 8px 14px; background: #2563eb; color: #fff;
            border: none; border-radius: 6px; cursor: pointer;
            font-size: 13px; box-shadow: 0 2px 6px rgba(0,0,0,.3);
        `;
        btn.onclick = () => {
            navigator.clipboard.writeText(json).then(() => {
                btn.textContent = '✅ Copied!';
                setTimeout(() => (btn.textContent = '📋 Copy localStorage'), 1500);
            });
            console.log('UGPhone localStorage:', data);
        };
        document.body.appendChild(btn);
    }

    window.addEventListener('load', () => {
        const data = extractLocalStorage();
        showPanel(data);
    });
})();

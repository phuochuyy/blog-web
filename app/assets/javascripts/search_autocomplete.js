// Search Autocomplete functionality
document.addEventListener('DOMContentLoaded', function() {
  const searchInput = document.getElementById('search-input');
  const suggestionsContainer = document.getElementById('search-suggestions');
  
  if (!searchInput || !suggestionsContainer) return;
  
  let debounceTimer;
  let currentRequest;
  
  // Debounced search function
  function debounce(func, wait) {
    return function executedFunction(...args) {
      const later = () => {
        clearTimeout(debounceTimer);
        func(...args);
      };
      clearTimeout(debounceTimer);
      debounceTimer = setTimeout(later, wait);
    };
  }
  
  // Fetch search suggestions
  function fetchSuggestions(query) {
    if (query.length < 2) {
      hideSuggestions();
      return;
    }
    
    // Cancel previous request if still pending
    if (currentRequest) {
      currentRequest.abort();
    }
    
    // Show loading state
    showSuggestions([{ text: 'Searching...', type: 'loading' }]);
    
    // Make request
    currentRequest = new XMLHttpRequest();
    currentRequest.open('GET', `/search/suggestions?q=${encodeURIComponent(query)}`, true);
    currentRequest.setRequestHeader('Accept', 'application/json');
    
    currentRequest.onload = function() {
      if (currentRequest.status === 200) {
        try {
          const suggestions = JSON.parse(currentRequest.responseText);
          if (suggestions.length > 0) {
            showSuggestions(suggestions);
          } else {
            hideSuggestions();
          }
        } catch (e) {
          console.error('Error parsing suggestions:', e);
          hideSuggestions();
        }
      } else {
        hideSuggestions();
      }
      currentRequest = null;
    };
    
    currentRequest.onerror = function() {
      hideSuggestions();
      currentRequest = null;
    };
    
    currentRequest.send();
  }
  
  // Show suggestions dropdown
  function showSuggestions(suggestions) {
    suggestionsContainer.innerHTML = '';
    
    suggestions.forEach(suggestion => {
      const item = document.createElement('div');
      item.className = 'suggestion-item';
      
      if (suggestion.type === 'loading') {
        item.innerHTML = `
          <div class="d-flex align-items-center">
            <div class="spinner-border spinner-border-sm me-2" role="status">
              <span class="visually-hidden">Loading...</span>
            </div>
            <span class="text-muted">${suggestion.text}</span>
          </div>
        `;
      } else {
        const icon = getSuggestionIcon(suggestion.type);
        item.innerHTML = `
          <div class="d-flex align-items-center">
            <i class="${icon} me-2 text-muted"></i>
            <span>${suggestion.text}</span>
            <small class="ms-auto text-muted">${suggestion.type}</small>
          </div>
        `;
        
        item.addEventListener('click', function() {
          searchInput.value = suggestion.text;
          hideSuggestions();
          // Trigger search
          searchInput.form.submit();
        });
      }
      
      suggestionsContainer.appendChild(item);
    });
    
    suggestionsContainer.style.display = 'block';
  }
  
  // Hide suggestions dropdown
  function hideSuggestions() {
    suggestionsContainer.style.display = 'none';
    suggestionsContainer.innerHTML = '';
  }
  
  // Get icon for suggestion type
  function getSuggestionIcon(type) {
    const icons = {
      'title': 'bi bi-file-text',
      'tag': 'bi bi-tag',
      'author': 'bi bi-person',
      'popular': 'bi bi-fire'
    };
    return icons[type] || 'bi bi-search';
  }
  
  // Debounced search function
  const debouncedFetchSuggestions = debounce(fetchSuggestions, 300);
  
  // Event listeners
  searchInput.addEventListener('input', function() {
    const query = this.value.trim();
    debouncedFetchSuggestions(query);
  });
  
  searchInput.addEventListener('focus', function() {
    const query = this.value.trim();
    if (query.length >= 2) {
      debouncedFetchSuggestions(query);
    }
  });
  
  // Hide suggestions when clicking outside
  document.addEventListener('click', function(e) {
    if (!searchInput.contains(e.target) && !suggestionsContainer.contains(e.target)) {
      hideSuggestions();
    }
  });
  
  // Handle keyboard navigation
  searchInput.addEventListener('keydown', function(e) {
    const suggestions = suggestionsContainer.querySelectorAll('.suggestion-item');
    const activeSuggestion = suggestionsContainer.querySelector('.suggestion-item.active');
    
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      if (activeSuggestion) {
        activeSuggestion.classList.remove('active');
        const next = activeSuggestion.nextElementSibling;
        if (next) {
          next.classList.add('active');
        } else {
          suggestions[0]?.classList.add('active');
        }
      } else {
        suggestions[0]?.classList.add('active');
      }
    } else if (e.key === 'ArrowUp') {
      e.preventDefault();
      if (activeSuggestion) {
        activeSuggestion.classList.remove('active');
        const prev = activeSuggestion.previousElementSibling;
        if (prev) {
          prev.classList.add('active');
        } else {
          suggestions[suggestions.length - 1]?.classList.add('active');
        }
      } else {
        suggestions[suggestions.length - 1]?.classList.add('active');
      }
    } else if (e.key === 'Enter') {
      if (activeSuggestion) {
        e.preventDefault();
        activeSuggestion.click();
      }
    } else if (e.key === 'Escape') {
      hideSuggestions();
    }
  });
});

// Enhanced search form functionality
document.addEventListener('DOMContentLoaded', function() {
  const searchForm = document.getElementById('advanced-search-form');
  if (!searchForm) return;
  
  // Form validation
  searchForm.addEventListener('submit', function(e) {
    const keywordInput = document.getElementById('q_title_or_body_cont');
    const hasFilters = document.querySelectorAll('input[type="checkbox"]:checked, select:not([value=""]), input[type="date"]:not([value=""])').length > 0;
    
    if (!keywordInput.value.trim() && !hasFilters) {
      e.preventDefault();
      alert('Please enter search keywords or select at least one filter.');
      keywordInput.focus();
      return false;
    }
  });
  
  // Clear all filters
  const clearFiltersBtn = document.getElementById('clear-filters');
  if (clearFiltersBtn) {
    clearFiltersBtn.addEventListener('click', function(e) {
      e.preventDefault();
      
      // Clear all form inputs
      searchForm.querySelectorAll('input[type="text"], input[type="date"], input[type="number"]').forEach(input => {
        input.value = '';
      });
      
      searchForm.querySelectorAll('input[type="checkbox"]').forEach(checkbox => {
        checkbox.checked = false;
      });
      
      searchForm.querySelectorAll('select').forEach(select => {
        select.selectedIndex = 0;
      });
      
      // Focus on keyword input
      document.getElementById('q_title_or_body_cont')?.focus();
    });
  }
  
  // Auto-submit on filter change (optional)
  const autoSubmitFilters = document.querySelectorAll('input[type="checkbox"], select');
  autoSubmitFilters.forEach(element => {
    element.addEventListener('change', function() {
      // Uncomment the line below to enable auto-submit on filter change
      // searchForm.submit();
    });
  });
});
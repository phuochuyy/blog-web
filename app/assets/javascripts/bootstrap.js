// Bootstrap 5: uses window.bootstrap (loaded from a CDN in the layout)
var bootstrap = window.bootstrap

// Initialize all Bootstrap components
document.addEventListener('DOMContentLoaded', function() {
  if (!bootstrap) return
  // Initialize tooltips
  var tooltipTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="tooltip"]'))
  var tooltipList = tooltipTriggerList.map(function (tooltipTriggerEl) {
    return new bootstrap.Tooltip(tooltipTriggerEl)
  })

  // Initialize popovers
  var popoverTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="popover"]'))
  var popoverList = popoverTriggerList.map(function (popoverTriggerEl) {
    return new bootstrap.Popover(popoverTriggerEl)
  })

  // Initialize modals
  var modalTriggerList = [].slice.call(document.querySelectorAll('[data-bs-toggle="modal"]'))
  modalTriggerList.forEach(function (modalTriggerEl) {
    modalTriggerEl.addEventListener('click', function (event) {
      event.preventDefault()
      var modal = new bootstrap.Modal(document.querySelector(modalTriggerEl.getAttribute('data-bs-target')))
      modal.show()
    })
  })

  // Initialize dropdowns
  var dropdownElementList = [].slice.call(document.querySelectorAll('.dropdown-toggle'))
  var dropdownList = dropdownElementList.map(function (dropdownToggleEl) {
    return new bootstrap.Dropdown(dropdownToggleEl)
  })

  // Initialize collapse
  var collapseElementList = [].slice.call(document.querySelectorAll('.collapse'))
  var collapseList = collapseElementList.map(function (collapseEl) {
    return new bootstrap.Collapse(collapseEl, { toggle: false })
  })

  // Initialize carousel
  var carouselElementList = [].slice.call(document.querySelectorAll('.carousel'))
  var carouselList = carouselElementList.map(function (carouselEl) {
    return new bootstrap.Collapse(carouselEl)
  })

  // Initialize alerts
  var alertList = document.querySelectorAll('.alert')
  alertList.forEach(function (alert) {
    new bootstrap.Alert(alert)
  })

  // Initialize offcanvas
  var offcanvasElementList = [].slice.call(document.querySelectorAll('.offcanvas'))
  var offcanvasList = offcanvasElementList.map(function (offcanvasEl) {
    return new bootstrap.Offcanvas(offcanvasEl)
  })

  // Initialize toasts
  var toastElList = [].slice.call(document.querySelectorAll('.toast'))
  var toastList = toastElList.map(function (toastEl) {
    return new bootstrap.Toast(toastEl)
  })

  // Auto-show toasts
  toastList.forEach(function (toast) {
    toast.show()
  })
})

// Custom Bootstrap functionality for the blog
document.addEventListener('DOMContentLoaded', function() {
  // Enhanced navbar functionality
  const navbar = document.querySelector('.navbar')
  if (navbar) {
    // Add scroll effect to navbar
    window.addEventListener('scroll', function() {
      if (window.scrollY > 50) {
        navbar.classList.add('navbar-scrolled')
      } else {
        navbar.classList.remove('navbar-scrolled')
      }
    })
  }

  // Enhanced search functionality
  const searchInput = document.getElementById('search-input')
  const searchSuggestions = document.getElementById('search-suggestions')
  
  if (searchInput && searchSuggestions) {
    let debounceTimer
    let currentRequest

    // Debounced search function
    function debounce(func, wait) {
      return function executedFunction(...args) {
        const later = () => {
          clearTimeout(debounceTimer)
          func(...args)
        }
        clearTimeout(debounceTimer)
        debounceTimer = setTimeout(later, wait)
      }
    }

    // Fetch search suggestions
    function fetchSuggestions(query) {
      if (query.length < 2) {
        hideSuggestions()
        return
      }

      // Cancel previous request if still pending
      if (currentRequest) {
        currentRequest.abort()
      }

      // Show loading state
      showSuggestions([{ text: 'Searching...', type: 'loading' }])

      // Make request
      currentRequest = new XMLHttpRequest()
      currentRequest.open('GET', `/search/suggestions?q=${encodeURIComponent(query)}`, true)
      currentRequest.setRequestHeader('Accept', 'application/json')

      currentRequest.onload = function() {
        if (currentRequest.status === 200) {
          try {
            const suggestions = JSON.parse(currentRequest.responseText)
            if (suggestions.length > 0) {
              showSuggestions(suggestions)
            } else {
              hideSuggestions()
            }
          } catch (e) {
            console.error('Error parsing suggestions:', e)
            hideSuggestions()
          }
        } else {
          hideSuggestions()
        }
        currentRequest = null
      }

      currentRequest.onerror = function() {
        hideSuggestions()
        currentRequest = null
      }

      currentRequest.send()
    }

    // Show suggestions dropdown
    function showSuggestions(suggestions) {
      searchSuggestions.innerHTML = ''

      suggestions.forEach(suggestion => {
        const item = document.createElement('div')
        item.className = 'suggestion-item'

        if (suggestion.type === 'loading') {
          item.innerHTML = `
            <div class="d-flex align-items-center">
              <div class="spinner-border spinner-border-sm me-2" role="status">
                <span class="visually-hidden">Loading...</span>
              </div>
              <span class="text-muted">${suggestion.text}</span>
            </div>
          `
        } else {
          const icon = getSuggestionIcon(suggestion.type)
          item.innerHTML = `
            <div class="d-flex align-items-center">
              <i class="${icon} me-2 text-muted"></i>
              <span>${suggestion.text}</span>
              <small class="ms-auto text-muted">${suggestion.type}</small>
            </div>
          `

          item.addEventListener('click', function() {
            searchInput.value = suggestion.text
            hideSuggestions()
            // Trigger search
            searchInput.form.submit()
          })
        }

        searchSuggestions.appendChild(item)
      })

      searchSuggestions.style.display = 'block'
    }

    // Hide suggestions dropdown
    function hideSuggestions() {
      searchSuggestions.style.display = 'none'
      searchSuggestions.innerHTML = ''
    }

    // Get icon for suggestion type
    function getSuggestionIcon(type) {
      const icons = {
        'title': 'bi bi-file-text',
        'tag': 'bi bi-tag',
        'author': 'bi bi-person',
        'popular': 'bi bi-fire'
      }
      return icons[type] || 'bi bi-search'
    }

    // Debounced search function
    const debouncedFetchSuggestions = debounce(fetchSuggestions, 300)

    // Event listeners
    searchInput.addEventListener('input', function() {
      const query = this.value.trim()
      debouncedFetchSuggestions(query)
    })

    searchInput.addEventListener('focus', function() {
      const query = this.value.trim()
      if (query.length >= 2) {
        debouncedFetchSuggestions(query)
      }
    })

    // Hide suggestions when clicking outside
    document.addEventListener('click', function(e) {
      if (!searchInput.contains(e.target) && !searchSuggestions.contains(e.target)) {
        hideSuggestions()
      }
    })

    // Handle keyboard navigation
    searchInput.addEventListener('keydown', function(e) {
      const suggestions = searchSuggestions.querySelectorAll('.suggestion-item')
      const activeSuggestion = searchSuggestions.querySelector('.suggestion-item.active')

      if (e.key === 'ArrowDown') {
        e.preventDefault()
        if (activeSuggestion) {
          activeSuggestion.classList.remove('active')
          const next = activeSuggestion.nextElementSibling
          if (next) {
            next.classList.add('active')
          } else {
            suggestions[0]?.classList.add('active')
          }
        } else {
          suggestions[0]?.classList.add('active')
        }
      } else if (e.key === 'ArrowUp') {
        e.preventDefault()
        if (activeSuggestion) {
          activeSuggestion.classList.remove('active')
          const prev = activeSuggestion.previousElementSibling
          if (prev) {
            prev.classList.add('active')
          } else {
            suggestions[suggestions.length - 1]?.classList.add('active')
          }
        } else {
          suggestions[suggestions.length - 1]?.classList.add('active')
        }
      } else if (e.key === 'Enter') {
        if (activeSuggestion) {
          e.preventDefault()
          activeSuggestion.click()
        }
      } else if (e.key === 'Escape') {
        hideSuggestions()
      }
    })
  }

  // Enhanced form functionality
  const forms = document.querySelectorAll('.needs-validation')
  forms.forEach(function(form) {
    form.addEventListener('submit', function(event) {
      if (!form.checkValidity()) {
        event.preventDefault()
        event.stopPropagation()
      }
      form.classList.add('was-validated')
    })
  })

  // Auto-dismiss alerts
  const alerts = document.querySelectorAll('.alert[data-bs-autohide]')
  alerts.forEach(function(alert) {
    const delay = parseInt(alert.getAttribute('data-bs-autohide')) || 5000
    setTimeout(function() {
      const bsAlert = new bootstrap.Alert(alert)
      bsAlert.close()
    }, delay)
  })

  // Enhanced card interactions
  const blogCards = document.querySelectorAll('.blog-card')
  blogCards.forEach(function(card) {
    card.addEventListener('mouseenter', function() {
      this.style.transform = 'translateY(-4px)'
    })
    
    card.addEventListener('mouseleave', function() {
      this.style.transform = 'translateY(0)'
    })
  })

  // Smooth scroll for anchor links
  document.querySelectorAll('a[href^="#"]').forEach(anchor => {
    anchor.addEventListener('click', function (e) {
      const href = this.getAttribute('href')
      // Skip links that are just "#" (like dropdown toggles)
      if (href === '#') {
        return
      }

      e.preventDefault()
      const target = document.querySelector(href)
      if (target) {
        // Calculate offset for fixed navbar
        const navbarHeight = document.querySelector('.navbar').offsetHeight
        const targetPosition = target.offsetTop - navbarHeight - 20 // 20px extra padding

        window.scrollTo({
          top: targetPosition,
          behavior: 'smooth'
        })
      }
    })
  })

  // Enhanced pagination
  const paginationLinks = document.querySelectorAll('.pagination .page-link')
  paginationLinks.forEach(function(link) {
    link.addEventListener('click', function(e) {
      // Add loading state
      const pagination = this.closest('.pagination')
      if (pagination) {
        pagination.style.opacity = '0.6'
        pagination.style.pointerEvents = 'none'
      }
    })
  })

  // Enhanced modal functionality
  const modals = document.querySelectorAll('.modal')
  modals.forEach(function(modal) {
    modal.addEventListener('show.bs.modal', function() {
      // Add fade-in animation
      this.classList.add('fade-in-up')
    })

    modal.addEventListener('hidden.bs.modal', function() {
      // Remove animation class
      this.classList.remove('fade-in-up')
    })
  })

  // Enhanced dropdown functionality
  const dropdowns = document.querySelectorAll('.dropdown')
  dropdowns.forEach(function(dropdown) {
    const toggle = dropdown.querySelector('.dropdown-toggle')
    const menu = dropdown.querySelector('.dropdown-menu')
    
    if (toggle && menu) {
      toggle.addEventListener('click', function(e) {
        e.preventDefault()
        e.stopPropagation()
        
        // Close other dropdowns
        document.querySelectorAll('.dropdown-menu.show').forEach(function(otherMenu) {
          if (otherMenu !== menu) {
            otherMenu.classList.remove('show')
          }
        })
        
        // Toggle current dropdown
        menu.classList.toggle('show')
      })
    }
  })

  // Close dropdowns when clicking outside
  document.addEventListener('click', function(e) {
    if (!e.target.closest('.dropdown')) {
      document.querySelectorAll('.dropdown-menu.show').forEach(function(menu) {
        menu.classList.remove('show')
      })
    }
  })

  // Enhanced button functionality
  const buttons = document.querySelectorAll('.btn')
  buttons.forEach(function(button) {
    button.addEventListener('click', function() {
      // Add ripple effect
      const ripple = document.createElement('span')
      ripple.classList.add('ripple')
      this.appendChild(ripple)
      
      setTimeout(function() {
        ripple.remove()
      }, 600)
    })
  })
})

// Export Bootstrap for use in other modules
window.bootstrap = bootstrap

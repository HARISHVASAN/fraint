class PremiumTimer {
    constructor() {
        // DOM elements
        this.timerDisplay = document.getElementById('timerDisplay');
        this.timerStatus = document.getElementById('timerStatus');
        this.startStopBtn = document.getElementById('startStopBtn');
        this.resetBtn = document.getElementById('resetBtn');
        this.lastTimeDisplay = document.getElementById('lastTimeDisplay');
        
        // Timer state
        this.startTime = null;
        this.elapsedTime = 0;
        this.timerInterval = null;
        this.isRunning = false;
        this.lastRunTime = null;
        
        // Initialize the app
        this.init();
    }
    
    init() {
        // Bind event listeners
        this.startStopBtn.addEventListener('click', () => this.toggleTimer());
        this.resetBtn.addEventListener('click', () => this.resetTimer());
        
        // Add keyboard shortcuts
        document.addEventListener('keydown', (e) => {
            if (e.code === 'Space') {
                e.preventDefault();
                this.toggleTimer();
            } else if (e.code === 'KeyR' && e.ctrlKey) {
                e.preventDefault();
                this.resetTimer();
            }
        });
        
        // Initialize display
        this.updateDisplay();
        this.updateStatus('Ready');
        
        console.log('Premium Timer initialized');
        console.log('Keyboard shortcuts: Space = Start/Stop, Ctrl+R = Reset');
    }
    
    toggleTimer() {
        if (this.isRunning) {
            this.stopTimer();
        } else {
            this.startTimer();
        }
    }
    
    startTimer() {
        if (this.isRunning) return;
        
        this.startTime = Date.now() - this.elapsedTime;
        this.isRunning = true;
        
        // Update button state
        this.updateStartStopButton();
        this.updateStatus('Running');
        
        // Add visual feedback
        this.timerDisplay.classList.add('running');
        
        // Start the interval
        this.timerInterval = setInterval(() => {
            this.elapsedTime = Date.now() - this.startTime;
            this.updateDisplay();
        }, 10); // Update every 10ms for smooth milliseconds
        
        console.log('Timer started');
    }
    
    stopTimer() {
        if (!this.isRunning) return;
        
        this.isRunning = false;
        clearInterval(this.timerInterval);
        this.timerInterval = null;
        
        // Save current time as last run time
        this.lastRunTime = this.elapsedTime;
        this.updateLastTimeDisplay();
        
        // Update button state
        this.updateStartStopButton();
        this.updateStatus('Stopped');
        
        // Remove visual feedback
        this.timerDisplay.classList.remove('running');
        
        console.log('Timer stopped at:', this.formatTime(this.elapsedTime));
    }
    
    resetTimer() {
        // Stop timer if running
        if (this.isRunning) {
            this.isRunning = false;
            clearInterval(this.timerInterval);
            this.timerInterval = null;
        }
        
        // Reset all values
        this.startTime = null;
        this.elapsedTime = 0;
        
        // Update UI
        this.updateDisplay();
        this.updateStartStopButton();
        this.updateStatus('Ready');
        
        // Remove visual feedback
        this.timerDisplay.classList.remove('running');
        
        console.log('Timer reset');
    }
    
    updateDisplay() {
        const formattedTime = this.formatTime(this.elapsedTime);
        this.timerDisplay.textContent = formattedTime;
    }
    
    updateLastTimeDisplay() {
        if (this.lastRunTime !== null) {
            const formattedTime = this.formatTime(this.lastRunTime);
            this.lastTimeDisplay.textContent = formattedTime;
        } else {
            this.lastTimeDisplay.textContent = '--:--:--';
        }
    }
    
    updateStartStopButton() {
        const icon = this.startStopBtn.querySelector('.btn-icon');
        const text = this.startStopBtn.querySelector('.btn-text');
        
        if (this.isRunning) {
            icon.textContent = '⏸';
            text.textContent = 'Stop';
            this.startStopBtn.classList.remove('btn--primary');
            this.startStopBtn.classList.add('btn--danger');
        } else {
            icon.textContent = '▶';
            text.textContent = 'Start';
            this.startStopBtn.classList.remove('btn--danger');
            this.startStopBtn.classList.add('btn--primary');
        }
    }
    
    updateStatus(status) {
        this.timerStatus.textContent = status;
        this.timerStatus.className = `timer-status timer-status--${status.toLowerCase()}`;
    }
    
    formatTime(milliseconds) {
        const totalSeconds = Math.floor(milliseconds / 1000);
        const minutes = Math.floor(totalSeconds / 60);
        const seconds = totalSeconds % 60;
        const ms = Math.floor((milliseconds % 1000) / 10); // Show centiseconds (10ms precision)
        
        return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}:${ms.toString().padStart(2, '0')}`;
    }
}

// Initialize the timer when the page loads
document.addEventListener('DOMContentLoaded', () => {
    new PremiumTimer();
});

// Add some additional CSS for the danger state
const style = document.createElement('style');
style.textContent = `
    .btn--danger {
        background: linear-gradient(135deg, #ef4444 0%, #dc2626 100%);
        color: white;
        box-shadow: 0 4px 6px -1px rgb(0 0 0 / 0.1), 0 2px 4px -2px rgb(0 0 0 / 0.1);
    }
    
    .btn--danger:hover:not(:disabled) {
        background: linear-gradient(135deg, #dc2626 0%, #b91c1c 100%);
        transform: translateY(-2px);
        box-shadow: 0 10px 15px -3px rgb(0 0 0 / 0.1), 0 4px 6px -4px rgb(0 0 0 / 0.1);
    }
    
    .btn--danger:active:not(:disabled) {
        transform: translateY(0);
        box-shadow: 0 1px 2px 0 rgb(0 0 0 / 0.05);
    }
    
    .timer-status--running {
        color: #10b981;
    }
    
    .timer-status--stopped {
        color: #ef4444;
    }
    
    .timer-status--ready {
        color: #64748b;
    }
`;
document.head.appendChild(style);

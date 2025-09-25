# Kissan module initialization
import sys
import os

# Add the FRA-SENTINEL directory to the Python path
fra_sentinel_path = os.path.join(os.path.dirname(__file__), 'FRA-SENTINEL')
if fra_sentinel_path not in sys.path:
    sys.path.append(fra_sentinel_path)

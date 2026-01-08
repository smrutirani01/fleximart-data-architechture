# path_helper.py - CORRECTED VERSION
import os
import pandas as pd

def get_project_root():
    """Get the absolute path to project root"""
    current_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(current_dir)  # Go up one level from scripts
    return project_root

def get_data_path(filename):
    """Get full path to data file"""
    project_root = get_project_root()
    return os.path.join(project_root, 'data', filename)

# Test it
if __name__ == "__main__":
    print("="*50)
    print("PATH HELPER TEST")
    print("="*50)
    
    root = get_project_root()
    print(f"Project root: {root}")
    
    # Check what files exist in data folder
    data_folder = os.path.join(root, 'data')
    print(f"\nData folder: {data_folder}")
    
    if os.path.exists(data_folder):
        print("✓ Data folder exists")
        print("\nFiles in data folder:")
        for file in os.listdir(data_folder):
            print(f"  - {file}")
    else:
        print("✗ Data folder does not exist!")
        print(f"\nCurrent directory structure:")
        for item in os.listdir(root):
            print(f"  - {item}")
    
    # Try to read the correct file
    print("\n" + "-"*50)
    print("Testing file reading...")
    
    # Try different possible filenames
    possible_filenames = [
        'customer_raw.csv',
        # 'customers.csv',
        # 'Customers.csv',
        # 'customers_rsm.csv'
    ]
    
    for filename in possible_filenames:
        file_path = get_data_path(filename)
        print(f"\nTrying: {filename}")
        print(f"Full path: {file_path}")
        
        if os.path.exists(file_path):
            print(f"✓ File exists!")
            try:
                df = pd.read_csv(file_path)
                print(f"✓ Successfully read file with {len(df)} records")
                print(f"  Columns: {list(df.columns)}")
                print(f"  First row: {df.iloc[0].to_dict()}")
                break
            except Exception as e:
                print(f"✗ Error reading file: {e}")
        else:
            print(f"✗ File does not exist")
    
    print("\n" + "="*50)
    print("TEST COMPLETE")
    print("="*50)
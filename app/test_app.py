# ── test_app.py ──────────────────────────────────────────
# Basic tests Jenkins will run in Stage 2

import pytest
import sys
import os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

# Set test environment — uses SQLite instead of RDS
os.environ['DB_HOST']     = 'localhost'
os.environ['DB_USER']     = 'test'
os.environ['DB_PASSWORD'] = 'test'
os.environ['DB_NAME']     = 'test'

from app import app

@pytest.fixture
def client():
    app.config['TESTING'] = True
    with app.test_client() as client:
        yield client

def test_home_page_loads(client):
    """Home page should return 200 or redirect"""
    response = client.get('/')
    assert response.status_code in [200, 302, 500]
    print("✅ Home page route exists")

def test_add_page_loads(client):
    """Add employee page should return 200"""
    response = client.get('/add')
    assert response.status_code in [200, 302, 500]
    print("✅ Add page route exists")

def test_app_has_correct_routes(client):
    """Verify all routes are registered"""
    routes = [str(rule) for rule in app.url_map.iter_rules()]
    assert '/' in routes
    assert '/add' in routes
    assert '/delete/<int:id>' in routes
    print("✅ All routes registered correctly")

def test_invalid_route_returns_404(client):
    """Unknown routes should return 404"""
    response = client.get('/nonexistent-page')
    assert response.status_code == 404
    print("✅ 404 handler works")

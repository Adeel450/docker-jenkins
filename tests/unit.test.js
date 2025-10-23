request = require('supertest');
express = require('express');

Mock the app
app = express();
(req, res) => {

'Hello from Docker Jenkins Pipeline!',
new Date().toISOString(),
'1.0.0'



(req, res) => {
status: 'healthy' });


Tests', () => {
/ should return welcome message', async () => {
response = await request(app).get('/');

from Docker Jenkins Pipeline!');



/health should return healthy status', async () => {
response = await request(app).get('/health');

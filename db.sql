-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: sbms_db
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `sbms_db`
--

/*!40000 DROP DATABASE IF EXISTS `sbms_db`*/;

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `sbms_db` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `sbms_db`;

--
-- Table structure for table `app_users`
--

DROP TABLE IF EXISTS `app_users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `app_users` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `created_at` datetime DEFAULT NULL,
  `email` varchar(255) DEFAULT NULL,
  `enabled` bit(1) NOT NULL,
  `mfa_enabled` bit(1) NOT NULL,
  `name` varchar(255) DEFAULT NULL,
  `password_hash` varchar(255) DEFAULT NULL,
  `role` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `UK4vj92ux8a2eehds1mdvmks473` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `app_users`
--

LOCK TABLES `app_users` WRITE;
/*!40000 ALTER TABLE `app_users` DISABLE KEYS */;
INSERT INTO `app_users` VALUES (1,'2026-05-18 13:19:10','admin@sbms.local','','\0','Admin','admin123','ADMIN'),(2,'2026-05-18 13:19:10','customer@sbms.local','','\0','Customer','customer123','CUSTOMER'),(3,'2026-05-18 13:19:10','finance@sbms.local','','\0','Finance Officer','finance123','FINANCE_OFFICER'),(4,'2026-05-18 14:08:09','tarin@gmail.com','','\0','tarin','123456','CUSTOMER'),(5,'2026-05-18 14:08:35','nowshin@gmail.com','','\0','nowshin','123456','CUSTOMER'),(6,'2026-05-18 14:09:00','tonni@gmail.com','','\0','tonni','123456','CUSTOMER'),(7,'2026-05-18 14:09:29','borsha@gmail.com','','\0','borsha','123456','CUSTOMER'),(8,'2026-05-18 17:21:41','new@gmail.com','\0','\0','new user','123456','CUSTOMER');
/*!40000 ALTER TABLE `app_users` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `audit_logs` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `action` varchar(255) DEFAULT NULL,
  `actor` varchar(255) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `details` varchar(1000) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=71 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `audit_logs`
--

LOCK TABLES `audit_logs` WRITE;
/*!40000 ALTER TABLE `audit_logs` DISABLE KEYS */;
INSERT INTO `audit_logs` VALUES (1,'LOGIN','admin@sbms.local','2026-05-18 13:20:42','User logged in'),(2,'LOGIN','customer@sbms.local','2026-05-18 13:24:01','User logged in'),(3,'SUBSCRIBE','customer@sbms.local','2026-05-18 13:24:21','Subscribed to plan Starter'),(4,'LOGIN','finance@sbms.local','2026-05-18 13:24:44','User logged in'),(5,'LOGIN','admin@sbms.local','2026-05-18 13:25:26','User logged in'),(6,'LOGIN','customer@sbms.local','2026-05-18 13:28:56','User logged in'),(7,'PAYMENT','customer@sbms.local','2026-05-18 13:29:34','Invoice 1 SUCCESS'),(8,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 13:29:49','Changed to ACTIVE'),(9,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 13:29:59','Changed to ACTIVE'),(10,'LOGIN','finance@sbms.local','2026-05-18 13:30:08','User logged in'),(11,'LOGIN','admin@sbms.local','2026-05-18 13:48:15','User logged in'),(12,'LOGIN','customer@sbms.local','2026-05-18 13:49:23','User logged in'),(13,'LOGIN','customer@sbms.local','2026-05-18 13:49:23','User logged in'),(14,'LOGIN','admin@sbms.local','2026-05-18 13:50:30','User logged in'),(15,'LOGIN','admin@sbms.local','2026-05-18 13:50:30','User logged in'),(16,'SUBSCRIBE','admin@sbms.local','2026-05-18 13:51:00','Subscribed to plan Starter'),(17,'LOGIN','customer@sbms.local','2026-05-18 13:52:06','User logged in'),(18,'LOGIN','customer@sbms.local','2026-05-18 13:52:06','User logged in'),(19,'LOGIN','admin@sbms.local','2026-05-18 14:06:26','User logged in'),(20,'LOGIN','admin@sbms.local','2026-05-18 14:07:34','User logged in'),(21,'SUBSCRIPTION_STATUS','admin@sbms.local','2026-05-18 14:07:47','Changed to CANCELLED'),(22,'REGISTER','tarin@gmail.com','2026-05-18 14:08:09','Registered as CUSTOMER'),(23,'REGISTER','nowshin@gmail.com','2026-05-18 14:08:35','Registered as CUSTOMER'),(24,'REGISTER','tonni@gmail.com','2026-05-18 14:09:00','Registered as CUSTOMER'),(25,'REGISTER','borsha@gmail.com','2026-05-18 14:09:29','Registered as CUSTOMER'),(26,'SUBSCRIBE','tarin@gmail.com','2026-05-18 14:10:17','Subscribed to plan Business'),(27,'LOGIN','tarin@gmail.com','2026-05-18 14:11:38','User logged in'),(28,'PAYMENT','tarin@gmail.com','2026-05-18 14:11:48','Invoice 3 SUCCESS'),(29,'LOGIN','finance@sbms.local','2026-05-18 14:12:00','User logged in'),(30,'PAYMENT','customer@sbms.local','2026-05-18 14:12:47','Invoice 1 SUCCESS'),(31,'PAYMENT','admin@sbms.local','2026-05-18 14:12:48','Invoice 2 SUCCESS'),(32,'LOGIN','admin@sbms.local','2026-05-18 14:48:36','User logged in'),(33,'LOGIN','admin@sbms.local','2026-05-18 14:49:59','User logged in'),(34,'LOGIN','finance@sbms.local','2026-05-18 14:51:17','User logged in'),(35,'RECURRING_BILLING','SYSTEM','2026-05-18 14:52:19','Generated 2 invoices'),(36,'LOGIN','tarin@gmail.com','2026-05-18 14:52:47','User logged in'),(37,'PAYMENT','tarin@gmail.com','2026-05-18 14:53:09','Invoice 6 SUCCESS'),(38,'LOGIN','admin@sbms.local','2026-05-18 14:53:14','User logged in'),(39,'SUBSCRIBE','tarin@gmail.com','2026-05-18 15:09:10','Subscribed to plan Starter'),(40,'CREATE_PLAN','ADMIN','2026-05-18 16:56:33','Created plan Pro '),(41,'LOGIN','admin@sbms.local','2026-05-18 16:59:29','User logged in'),(42,'DEACTIVATE_PLAN','ADMIN','2026-05-18 16:59:41','Deactivated plan Pro '),(43,'DEACTIVATE_PLAN','ADMIN','2026-05-18 16:59:51','Deactivated plan Pro '),(44,'CREATE_PLAN','ADMIN','2026-05-18 17:01:05','Created plan Pro 20'),(45,'LOGIN','customer@sbms.local','2026-05-18 17:01:45','User logged in'),(46,'PAYMENT','customer@sbms.local','2026-05-18 17:02:13','Invoice 4 SUCCESS'),(47,'PAYMENT','customer@sbms.local','2026-05-18 17:02:16','Invoice 5 SUCCESS'),(48,'LOGIN','admin@sbms.local','2026-05-18 17:02:21','User logged in'),(49,'LOGIN','tarin@gmail.com','2026-05-18 17:04:54','User logged in'),(50,'LOGIN','admin@sbms.local','2026-05-18 17:05:40','User logged in'),(51,'SUBSCRIBE','tonni@gmail.com','2026-05-18 17:09:53','Subscribed to plan Pro 20'),(52,'LOGIN','tonni@gmail.com','2026-05-18 17:10:32','User logged in'),(53,'PAYMENT','tonni@gmail.com','2026-05-18 17:11:12','Invoice 8 SUCCESS'),(54,'LOGIN','admin@sbms.local','2026-05-18 17:11:27','User logged in'),(55,'SUBSCRIPTION_STATUS','tonni@gmail.com','2026-05-18 17:12:42','Changed to ACTIVE'),(56,'SUBSCRIPTION_STATUS','tarin@gmail.com','2026-05-18 17:12:42','Changed to ACTIVE'),(57,'SUBSCRIPTION_STATUS','tarin@gmail.com','2026-05-18 17:12:43','Changed to ACTIVE'),(58,'SUBSCRIPTION_STATUS','admin@sbms.local','2026-05-18 17:12:44','Changed to ACTIVE'),(59,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 17:12:45','Changed to ACTIVE'),(60,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 17:12:51','Changed to PAUSED'),(61,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 17:12:54','Changed to ACTIVE'),(62,'LOGIN','admin@sbms.local','2026-05-18 17:14:21','User logged in'),(63,'REGISTER','new@gmail.com','2026-05-18 17:21:41','Registered as CUSTOMER'),(64,'LOGIN','admin@sbms.local','2026-05-18 17:24:34','User logged in'),(65,'DELETE_USER','ADMIN','2026-05-18 17:29:44','Deleted user new@gmail.com'),(66,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 17:29:58','Changed to CANCELLED'),(67,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 17:29:59','Changed to ACTIVE'),(68,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 17:30:02','Changed to PAUSED'),(69,'SUBSCRIPTION_STATUS','customer@sbms.local','2026-05-18 17:30:04','Changed to ACTIVE'),(70,'LOGIN','admin@sbms.local','2026-05-18 17:30:37','User logged in');
/*!40000 ALTER TABLE `audit_logs` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `invoices`
--

DROP TABLE IF EXISTS `invoices`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `invoices` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `amount` decimal(19,2) DEFAULT NULL,
  `created_at` datetime DEFAULT NULL,
  `due_date` date DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `subscription_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKekyltlmwbronx3ubn5it0346p` (`subscription_id`),
  CONSTRAINT `FKekyltlmwbronx3ubn5it0346p` FOREIGN KEY (`subscription_id`) REFERENCES `subscriptions` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `invoices`
--

LOCK TABLES `invoices` WRITE;
/*!40000 ALTER TABLE `invoices` DISABLE KEYS */;
INSERT INTO `invoices` VALUES (1,523.95,'2026-05-18 13:24:21','2026-05-25','PAID',1),(2,523.95,'2026-05-18 13:51:00','2026-05-25','PAID',2),(3,1611.43,'2026-05-18 14:10:17','2026-05-25','PAID',3),(4,523.95,'2026-05-18 14:51:48','2026-05-25','PAID',1),(5,523.95,'2026-05-18 14:52:19','2026-05-25','PAID',1),(6,1611.43,'2026-05-18 14:52:19','2026-05-25','PAID',3),(7,523.95,'2026-05-18 15:09:10','2026-05-25','DUE',4),(8,1000.00,'2026-05-18 17:09:53','2026-05-25','PAID',5);
/*!40000 ALTER TABLE `invoices` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `notifications` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `message` varchar(1000) DEFAULT NULL,
  `read_flag` bit(1) NOT NULL,
  `sent_at` datetime DEFAULT NULL,
  `subject` varchar(255) DEFAULT NULL,
  `user_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKkxpkwudgh8fqu6yqw1evf53u1` (`user_id`),
  CONSTRAINT `FKkxpkwudgh8fqu6yqw1evf53u1` FOREIGN KEY (`user_id`) REFERENCES `app_users` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=16 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `notifications`
--

LOCK TABLES `notifications` WRITE;
/*!40000 ALTER TABLE `notifications` DISABLE KEYS */;
INSERT INTO `notifications` VALUES (1,'Your Starter subscription is active. Invoice #1 is due.','\0','2026-05-18 13:24:21','Subscription activated',2),(2,'Payment for invoice #1 was SUCCESS.','\0','2026-05-18 13:29:34','Payment successful',2),(3,'Your Starter subscription is active. Invoice #2 is due.','\0','2026-05-18 13:51:00','Subscription activated',1),(4,'Your Business subscription is active. Invoice #3 is due.','\0','2026-05-18 14:10:17','Subscription activated',4),(5,'Payment for invoice #3 was SUCCESS.','\0','2026-05-18 14:11:48','Payment successful',4),(6,'Payment for invoice #1 was SUCCESS.','\0','2026-05-18 14:12:47','Payment successful',2),(7,'Payment for invoice #2 was SUCCESS.','\0','2026-05-18 14:12:48','Payment successful',1),(8,'A new invoice has been generated for Starter.','\0','2026-05-18 14:52:19','Invoice generated',2),(9,'A new invoice has been generated for Business.','\0','2026-05-18 14:52:19','Invoice generated',4),(10,'Payment for invoice #6 was SUCCESS.','\0','2026-05-18 14:53:09','Payment successful',4),(11,'Your Starter subscription is active. Invoice #7 is due.','\0','2026-05-18 15:09:10','Subscription activated',4),(12,'Payment for invoice #4 was SUCCESS.','\0','2026-05-18 17:02:13','Payment successful',2),(13,'Payment for invoice #5 was SUCCESS.','\0','2026-05-18 17:02:16','Payment successful',2),(14,'Your Pro 20 subscription is active. Invoice #8 is due.','\0','2026-05-18 17:09:53','Subscription activated',6),(15,'Payment for invoice #8 was SUCCESS.','\0','2026-05-18 17:11:12','Payment successful',6);
/*!40000 ALTER TABLE `notifications` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `payments`
--

DROP TABLE IF EXISTS `payments`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `payments` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `amount` decimal(19,2) DEFAULT NULL,
  `payment_date` datetime DEFAULT NULL,
  `payment_status` varchar(255) DEFAULT NULL,
  `transaction_id` varchar(255) DEFAULT NULL,
  `invoice_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKrbqec6be74wab8iifh8g3i50i` (`invoice_id`),
  CONSTRAINT `FKrbqec6be74wab8iifh8g3i50i` FOREIGN KEY (`invoice_id`) REFERENCES `invoices` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `payments`
--

LOCK TABLES `payments` WRITE;
/*!40000 ALTER TABLE `payments` DISABLE KEYS */;
INSERT INTO `payments` VALUES (1,523.95,'2026-05-18 13:29:34','SUCCESS','TXN-1D1F5DD3',1),(2,1611.43,'2026-05-18 14:11:48','SUCCESS','TXN-C41EADA0',3),(3,523.95,'2026-05-18 14:12:47','SUCCESS','TXN-4B745C23',1),(4,523.95,'2026-05-18 14:12:48','SUCCESS','TXN-EB5D8BA5',2),(5,1611.43,'2026-05-18 14:53:08','SUCCESS','TXN-76067678',6),(6,523.95,'2026-05-18 17:02:12','SUCCESS','TXN-8DD7E3D0',4),(7,523.95,'2026-05-18 17:02:16','SUCCESS','TXN-EFFEF7DE',5),(8,1000.00,'2026-05-18 17:11:12','SUCCESS','TXN-D9C18636',8);
/*!40000 ALTER TABLE `payments` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscription_plans`
--

DROP TABLE IF EXISTS `subscription_plans`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `subscription_plans` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `active` bit(1) NOT NULL,
  `billing_cycle` varchar(255) DEFAULT NULL,
  `description` varchar(255) DEFAULT NULL,
  `name` varchar(255) DEFAULT NULL,
  `price` decimal(19,2) DEFAULT NULL,
  `tax_rate` decimal(19,2) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscription_plans`
--

LOCK TABLES `subscription_plans` WRITE;
/*!40000 ALTER TABLE `subscription_plans` DISABLE KEYS */;
INSERT INTO `subscription_plans` VALUES (1,'','MONTHLY','For small teams and lab demos','Starter',499.00,5.00),(2,'','MONTHLY','Recurring billing for growing companies','Business',1499.00,7.50),(3,'','YEARLY','Annual billing with finance reporting','Enterprise',12999.00,10.00),(4,'\0','MONTHLY','','Pro ',0.00,0.00),(5,'','MONTHLY','20 Mbps super unlimited speed','Pro 20',1000.00,0.00);
/*!40000 ALTER TABLE `subscription_plans` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `subscriptions`
--

DROP TABLE IF EXISTS `subscriptions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `subscriptions` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `end_date` date DEFAULT NULL,
  `start_date` date DEFAULT NULL,
  `status` varchar(255) DEFAULT NULL,
  `plan_id` bigint(20) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `FKg41f5iev0mretaqhvepf0lks0` (`plan_id`),
  KEY `FK1n4vskik87od4wdk9xgvewuxe` (`user_id`),
  CONSTRAINT `FK1n4vskik87od4wdk9xgvewuxe` FOREIGN KEY (`user_id`) REFERENCES `app_users` (`id`),
  CONSTRAINT `FKg41f5iev0mretaqhvepf0lks0` FOREIGN KEY (`plan_id`) REFERENCES `subscription_plans` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `subscriptions`
--

LOCK TABLES `subscriptions` WRITE;
/*!40000 ALTER TABLE `subscriptions` DISABLE KEYS */;
INSERT INTO `subscriptions` VALUES (1,'2026-05-18','2026-05-18','ACTIVE',1,2),(2,'2026-05-18','2026-05-18','ACTIVE',1,1),(3,NULL,'2026-05-18','ACTIVE',2,4),(4,NULL,'2026-05-18','ACTIVE',1,4),(5,NULL,'2026-05-18','ACTIVE',5,6);
/*!40000 ALTER TABLE `subscriptions` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping events for database 'sbms_db'
--

--
-- Dumping routines for database 'sbms_db'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-05-18 23:32:17

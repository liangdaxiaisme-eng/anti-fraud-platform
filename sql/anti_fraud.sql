# Host: localhost  (Version: 5.7.26)
# Date: 2026-06-21 00:52:30
# Generator: MySQL-Front 5.3  (Build 4.234)

/*!40101 SET NAMES utf8 */;

#
# Structure for table "ai_consultation"
#

CREATE TABLE `ai_consultation` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL COMMENT '用户ID',
  `question` text NOT NULL COMMENT '用户提问',
  `answer` text NOT NULL COMMENT 'AI回答',
  `model` varchar(50) DEFAULT 'deepseek' COMMENT '使用的模型',
  `tokens_used` int(11) DEFAULT '0' COMMENT '消耗token数',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_created` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='AI咨询记录表';

#
# Data for table "ai_consultation"
#

INSERT INTO `ai_consultation` VALUES (1,1,'什么是电信诈骗','电信诈骗是指犯罪分子利用电话、短信、网络等通讯手段，编造虚假信息或设置骗局，诱使受害人转账或提供个人敏感信息（如银行卡号、密码、验证码等），从而非法获取钱财的犯罪行为。简单说，就是“不见面、不接触，靠一个电话或一条消息就能骗走你的钱”。\n\n常见的电信诈骗类型包括：\n- **冒充公检法**：骗子假装警察、检察官、法官，说你涉嫌洗钱或犯罪，要求把钱转到“安全账户”。\n- **刷单返利**：先让你做几单小任务给点甜头，再要求大额投入，最后卷款跑路。\n- **虚假贷款**：声称“无抵押、低利息”，但先让你交“手续费”、“保证金”。\n- **杀猪盘**：通过交友平台建立感情，再诱导你投资或赌博。\n- **网购退款**：谎称商品有问题要退款，让你点击钓鱼链接或提供验证码。\n\n**关键防范原则**：凡是陌生电话提到“转账、汇款、安全账户、验证码”的，基本都是诈骗！遇到可疑情况，第一时间挂断电话，拨打110或反诈专线96110核实。','deepseek',0,'2026-06-20 20:42:22'),(2,1,'测试带token','收到测试！我是你的反诈AI助手，随时为你识别诈骗套路、分析可疑情况。请直接描述你遇到的任何疑似诈骗场景（如“有人让我转账到安全账户”、“收到中奖短信”等），我会帮你判断并给出防范建议。安全第一，不懂就问！ 😊','deepseek',0,'2026-06-20 20:50:14'),(3,2,'什么是电信诈骗','电信诈骗是指犯罪分子通过电话、短信、网络等远程通讯工具，虚构事实或隐瞒真相，诱骗受害人转账或提供个人信息（如银行卡号、验证码等）的犯罪行为。这类诈骗通常具有以下特点：\n\n1. **非接触性**：骗子全程不露面，仅通过电话或网络联系。  \n2. **伪装身份**：冒充公检法、客服、领导、亲友等角色。  \n3. **制造紧急情况**：如“账户异常”“涉嫌犯罪”“快递丢失补款”等，逼迫你快速操作。  \n4. **要求转账或泄露信息**：最终目的是让你汇款或提供隐私信息。\n\n**常见套路举例**：\n- “你涉嫌洗钱，需要把资金转到‘安全账户’。”  \n- “刷单兼职日赚千元，先交保证金。”  \n- “我是你领导，立刻转账给客户。”  \n\n**防范要点**：  \n- 凡是陌生电话提到“转账”“安全账户”“验证码”的，直接挂断。  \n- 公检法不会通过电话办案，更不要求转账。  \n- 不轻信“高回报低风险”的理财或刷单信息。  \n\n如果遇到类似情况，请立即挂断并拨打96110（反诈专线）咨询，或直接报警！需要我帮你分析具体场景吗？','deepseek',0,'2026-06-20 21:42:14'),(4,1,'你好','你好！很高兴能为你服务。我是你的反诈助手，专门帮你识别和防范各种诈骗手段。如果你遇到可疑的情况、接到奇怪的电话、收到可疑的短信或链接，或者对某些事情感到不安，随时告诉我，我会帮你分析、给出建议。常见诈骗类型有刷单返利、冒充客服、虚假投资、杀猪盘、冒充公检法等。你有任何问题或需要帮助的地方吗？','deepseek',0,'2026-06-20 22:22:14'),(5,1,'你好','您好！我是您的反诈小助手，很高兴为您服务！如果您遇到任何可疑信息、电话、短信或网络链接，随时都可以告诉我。比如：  \n- 有人让您转账、提供验证码？  \n- 收到“中奖”“退税”“贷款”类通知？  \n- 遇到“公检法”要求配合调查？  \n  \n别担心，我会帮您分析风险，教您如何应对。现在请说说您遇到的情况吧！ 😊','deepseek',0,'2026-06-21 00:47:09');

#
# Structure for table "ai_knowledge"
#

CREATE TABLE `ai_knowledge` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL COMMENT '知识标题',
  `content` text NOT NULL COMMENT '知识内容',
  `category` varchar(50) DEFAULT '' COMMENT '知识分类',
  `keywords` varchar(500) DEFAULT '' COMMENT '关键词(逗号分隔)',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态: 0=禁用, 1=正常',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COMMENT='AI知识库表';

#
# Data for table "ai_knowledge"
#

INSERT INTO `ai_knowledge` VALUES (1,'刷单诈骗识别','任何要求你先垫付资金做任务的兼职都是刷单诈骗。骗子通常通过QQ群、微信群发布兼职信息，先给你几十元小额返利获取信任，然后诱导你做大额任务，最后以各种理由拒绝返款。记住：凡是刷单都是诈骗。','常见诈骗','刷单,兼职,返利,垫付',1,'2026-06-20 14:06:23','2026-06-20 14:06:23'),(2,'冒充公检法诈骗识别','骗子冒充公安局、检察院、法院工作人员，声称你涉嫌洗钱、贩毒等犯罪，要求将资金转入\"安全账户\"配合调查。公安机关绝对不会通过电话办案，更不会要求转账到所谓的\"安全账户\"。遇到此类电话，直接挂断并拨打110核实。','常见诈骗','公检法,安全账户,通缉令,电话办案',1,'2026-06-20 14:06:23','2026-06-20 14:06:23'),(3,'杀猪盘诈骗识别','杀猪盘是指骗子通过社交平台建立恋爱关系，取得信任后诱导投资、赌博的诈骗手法。骗子通常会嘘寒问暖包装人设，频繁发红包建立信任，然后以\"带你赚钱\"等名义诱导你在虚假平台充值。警惕所有带你\"赚钱\"的网恋对象。','常见诈骗','杀猪盘,网恋,投资,虚假平台',1,'2026-06-20 14:06:23','2026-06-20 14:06:23'),(4,'注销校园贷诈骗识别','骗子冒充网贷平台客服，称你注册过校园贷需要注销额度，否则影响征信。然后诱导你从正规网贷平台借款并转入他们指定的\"对公账户\"。银监会早已明令禁止校园贷，不存在所谓的\"注销额度\"操作。接到此类电话立即挂断。','常见诈骗','校园贷,注销,征信,网贷',1,'2026-06-20 14:06:23','2026-06-20 14:06:23'),(5,'网络贷款诈骗识别','骗子以\"无抵押、秒到账\"为诱饵，诱导你下载虚假贷款APP。当你提交申请后，会以\"手续费\"\"保证金\"\"解冻费\"等理由要求先转账。正规贷款机构不会在放款前收取任何费用。需要你先交钱的贷款都是诈骗。','常见诈骗','贷款,无抵押,手续费,解冻金',1,'2026-06-20 14:06:23','2026-06-20 14:06:23'),(6,'冒充客服退款诈骗识别','骗子冒充淘宝、京东等平台客服，声称你的订单有问题需要退款，诱导你添加QQ或微信，然后发送钓鱼链接或二维码套取你的银行卡信息。正规平台退款会原路返回，不会要求你提供银行卡密码或验证码。','常见诈骗','客服退款,钓鱼链接,验证码,快递丢失',1,'2026-06-20 14:06:23','2026-06-20 14:06:23');

#
# Structure for table "fraud_category"
#

CREATE TABLE `fraud_category` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL COMMENT '分类名称',
  `icon` varchar(500) DEFAULT '' COMMENT '图标URL',
  `sort_order` int(11) DEFAULT '0' COMMENT '排序',
  `status` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4;

#
# Data for table "fraud_category"
#

INSERT INTO `fraud_category` VALUES (1,'网络刷单诈骗','https://ui-avatars.com/api/?name=刷单&background=1890ff&color=fff&rounded=true&font-size=0.4',1,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(2,'冒充公检法诈骗','https://ui-avatars.com/api/?name=公检法&background=ff4d4f&color=fff&rounded=true&font-size=0.4',2,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(3,'虚假投资理财','https://ui-avatars.com/api/?name=理财&background=52c41a&color=fff&rounded=true&font-size=0.4',3,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(4,'网络贷款诈骗','',4,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(5,'冒充客服退款','',5,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(6,'杀猪盘诈骗','',6,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(7,'虚假购物诈骗','',7,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(8,'冒充领导熟人','',8,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(9,'校园贷诈骗','',9,1,'2026-06-20 14:06:22','2026-06-20 14:06:22'),(10,'兼职诈骗','',10,1,'2026-06-20 14:06:22','2026-06-20 14:06:22');

#
# Structure for table "profession_push_rule"
#

CREATE TABLE `profession_push_rule` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `profession` varchar(50) NOT NULL COMMENT '职业',
  `content_id` bigint(20) NOT NULL COMMENT '推送内容ID',
  `priority` int(11) DEFAULT '0' COMMENT '优先级',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态: 0=禁用, 1=正常',
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_profession` (`profession`),
  KEY `idx_content` (`content_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='职业推送规则表';

#
# Data for table "profession_push_rule"
#


#
# Structure for table "user"
#

CREATE TABLE `user` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `username` varchar(50) NOT NULL COMMENT '用户名',
  `password` varchar(255) NOT NULL COMMENT '密码(BCrypt加密)',
  `nickname` varchar(100) DEFAULT '' COMMENT '昵称',
  `phone` varchar(20) DEFAULT '' COMMENT '手机号',
  `email` varchar(100) DEFAULT '' COMMENT '邮箱',
  `avatar` varchar(500) DEFAULT '' COMMENT '头像URL',
  `profession` varchar(50) DEFAULT '' COMMENT '职业(用于定向推送)',
  `role` int(11) NOT NULL,
  `status` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`),
  KEY `idx_username` (`username`),
  KEY `idx_role` (`role`),
  KEY `idx_profession` (`profession`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

#
# Data for table "user"
#

INSERT INTO `user` VALUES (1,'admin','$2a$10$R59mNQyyIlcVawbohfOl3.LZDRB88zRprHvTiU09upBeNmANkNJ4G','系统管理员','','','','',1,1,'2026-06-20 14:06:23','2026-06-20 14:06:23'),(2,'111','$2a$10$G92rH7hw9nyPeQRzGJ41MuomJOGslyQehZoSconFC4iJ9cDN8C1YG','1111','',NULL,NULL,'医生',0,1,'2026-06-20 14:06:23','2026-06-20 14:06:23');

#
# Structure for table "fraud_content"
#

CREATE TABLE `fraud_content` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `title` varchar(200) NOT NULL COMMENT '标题',
  `summary` varchar(500) DEFAULT '' COMMENT '摘要',
  `content` text NOT NULL COMMENT '正文内容(富文本)',
  `cover_image` varchar(500) DEFAULT '' COMMENT '封面图URL',
  `category_id` bigint(20) NOT NULL COMMENT '分类ID',
  `author_id` bigint(20) NOT NULL COMMENT '作者ID(管理员)',
  `content_type` int(11) NOT NULL,
  `is_pinned` int(11) NOT NULL,
  `view_count` int(11) NOT NULL DEFAULT '0' COMMENT '浏览次数',
  `status` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_category` (`category_id`),
  KEY `idx_author` (`author_id`),
  KEY `idx_status_pinned` (`status`,`is_pinned`,`created_at`),
  CONSTRAINT `FK_content_category` FOREIGN KEY (`category_id`) REFERENCES `fraud_category` (`id`),
  CONSTRAINT `FK_content_user` FOREIGN KEY (`author_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COMMENT='反诈内容表';

#
# Data for table "fraud_content"
#

INSERT INTO `fraud_content` VALUES (1,'警惕新型网络刷单诈骗：足不出户日赚千元？','客服主动找上门，小额返利大额诈骗，揭秘最新刷单连环套路。','骗子通常会先给你几十块钱的甜头，然后诱导你做大额任务...','https://pic.imgdb.cn/item/6645c3620ea9cb148f1f7d2f.jpg',1,1,0,0,167,0,'2026-06-20 14:06:23','2026-06-20 23:48:34',NULL),(2,'遇到\"公检法\"来电不要慌，一招教你识破！','自称查案需要把钱转入安全账户？公安机关绝对不会通过电话办案！','遇到自称警察的人，首先要求对方通过属地派出所当面核实...','https://pic.imgdb.cn/item/6645c3850ea9cb148f1fd219.jpg',2,1,1,0,344,1,'2026-06-20 14:06:23','2026-06-20 23:52:41',NULL),(3,'杀猪盘预警：那个带你赚钱的网恋对象','嘘寒问暖包装人设，诱导投资理财，带你走向倾家荡产的深渊。','所有带你赚钱的网友都是骗子，切记不要在未知的平台上充值...','https://pic.imgdb.cn/item/6645c3a30ea9cb148f20109d.jpg',6,1,0,0,90,1,'2026-06-20 14:06:23','2026-06-20 14:06:23',NULL),(4,'注销校园贷？这是盯上了你的钱包','冒充平台客服以影响征信为由，诱导学生开启贷款并转账。','银监会早就禁止了校园贷，所谓的注销额度都是骗人的...','https://pic.imgdb.cn/item/6645c3b90ea9cb148f20438f.jpg',9,1,2,0,46,1,'2026-06-20 14:06:23','2026-06-20 14:06:23',NULL);

#
# Structure for table "feedback"
#

CREATE TABLE `feedback` (
  `id` bigint(20) NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) NOT NULL COMMENT '用户ID',
  `content_id` bigint(20) DEFAULT NULL COMMENT '关联内容ID(可为空)',
  `content` text NOT NULL COMMENT '反馈内容',
  `reply` text COMMENT '管理员回复',
  `replied_by` bigint(20) DEFAULT NULL COMMENT '回复管理员ID',
  `replied_at` datetime DEFAULT NULL COMMENT '回复时间',
  `status` int(11) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_user` (`user_id`),
  KEY `idx_status` (`status`),
  CONSTRAINT `FK_feedback_user` FOREIGN KEY (`user_id`) REFERENCES `user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户反馈表';

#
# Data for table "feedback"
#

INSERT INTO `feedback` VALUES (1,1,NULL,'这是一个测试反馈，系统一直提示错误',NULL,NULL,NULL,0,'2026-06-20 19:00:44','2026-06-20 19:00:44'),(8,1,NULL,'APP的AI反诈助手回复太慢了，经常网络超时，希望能在弱网环境下优化一下体验。',NULL,NULL,NULL,0,'2026-06-20 17:08:03','2026-06-20 17:08:03'),(9,1,NULL,'这篇关于“冒充公检法”的案例解析非常实用，我妈妈差点就上当了，希望能多出一些针对中老年人的图文案例。',NULL,NULL,NULL,0,'2026-06-20 14:08:03','2026-06-20 14:08:03'),(10,1,NULL,'发现一个极其隐蔽的兼职刷单诈骗群，群号是8739201，他们用正规电商平台的链接做伪装，请管理员尽快曝光！',NULL,NULL,NULL,0,'2026-06-19 19:08:03','2026-06-19 19:08:03'),(11,1,NULL,'建议在首页增加一个“一键拨打96110”的悬浮按钮，遇到紧急情况可以马上报警。',NULL,NULL,NULL,0,'2026-06-18 19:08:03','2026-06-18 19:08:03'),(12,1,NULL,'我提交的举报信息怎么一直没有跟进结果？','您好，您的举报已由系统记录并提交至人工审核池，经核实该线索有效，平台已对相关诈骗账号进行标记，感谢您的支持！',1,NULL,1,'2026-06-17 19:08:03','2026-06-19 19:08:03'),(13,1,NULL,'文章里的部分配图挂了，显示加载失败，排版也有点乱，请修复。','感谢反馈，配图服务器的CDN节点已修复完毕，请清除应用缓存后重新查看。',1,NULL,1,'2026-06-16 19:08:03','2026-06-18 19:08:03'),(14,2,NULL,'11111',NULL,NULL,NULL,0,'2026-06-20 20:05:48','2026-06-20 20:05:48'),(15,2,NULL,'11111',NULL,NULL,NULL,0,'2026-06-20 20:23:33','2026-06-20 20:23:33'),(16,2,NULL,'11111',NULL,NULL,NULL,0,'2026-06-20 20:24:09','2026-06-20 20:24:09'),(17,2,NULL,'2222','222',1,NULL,1,'2026-06-20 20:27:25','2026-06-21 00:28:45');
